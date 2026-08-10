import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let desiredWindowLevel: NSWindow.Level = {
        let screenSaverLevel = NSWindow.Level.screenSaver.rawValue
        let shieldingLevel = Int(CGShieldingWindowLevel())
        let assistiveLevel = Int(CGWindowLevelForKey(.assistiveTechHighWindow))
        let maximumLevel = Int(CGWindowLevelForKey(.maximumWindow))
        return NSWindow.Level(rawValue: min(max(max(screenSaverLevel, shieldingLevel), assistiveLevel), maximumLevel))
    }()
    private let topmostInterval: TimeInterval = 0.5
    private let cursorRehideThrottle: TimeInterval = 0.05
    private let cursorHardRehideInterval: TimeInterval = 15.0
    private let displayRebuildDelay: TimeInterval = 0.75
    private let transparentCursor: NSCursor = {
        let image = NSImage(size: NSSize(width: 16, height: 16))
        return NSCursor(image: image, hotSpot: .zero)
    }()

    private var windows: [BlackoutWindow] = []
    private var globalClickMonitor: Any?
    private var localClickMonitor: Any?
    private var localKeyMonitor: Any?
    private var globalMotionMonitor: Any?
    private var localMotionMonitor: Any?
    private var appNotificationObservers: [NSObjectProtocol] = []
    private var workspaceNotificationObservers: [NSObjectProtocol] = []
    private var cursorHidden = false
    private var nsCursorHideState = CursorHideState()
    private var displayCursorHideStates: [CGDirectDisplayID: CursorHideState] = [:]
    private var lastCursorRehideAt: TimeInterval = 0
    private var lastHardCursorHideAt: TimeInterval = 0
    private var topmostTimer: Timer?
    private var processActivity: NSObjectProtocol?
    private var displayTransitionState = DisplayTransitionState()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Remove menu to avoid keyboard shortcuts like Cmd+Q.
        NSApp.mainMenu = NSMenu()

        processActivity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Keep blackout overlay and cursor suppression active"
        )

        NSApp.activate(ignoringOtherApps: true)
        createWindows(for: NSScreen.screens)
        applyPresentationOptions()
        hideCursor()
        installKeyboardMonitor()
        installReassertionObservers()
        scheduleInitialCursorRehide()
        startTopmostTimer()

        // Avoid quitting immediately from the mouse click used to launch the app.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.installPointerEventMonitors()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopTopmostTimer()
        showCursorIfNeeded()
        if let processActivity {
            ProcessInfo.processInfo.endActivity(processActivity)
            self.processActivity = nil
        }
        if let globalClickMonitor {
            NSEvent.removeMonitor(globalClickMonitor)
        }
        if let localClickMonitor {
            NSEvent.removeMonitor(localClickMonitor)
        }
        if let localKeyMonitor {
            NSEvent.removeMonitor(localKeyMonitor)
        }
        if let globalMotionMonitor {
            NSEvent.removeMonitor(globalMotionMonitor)
        }
        if let localMotionMonitor {
            NSEvent.removeMonitor(localMotionMonitor)
        }
        for observer in appNotificationObservers {
            NotificationCenter.default.removeObserver(observer)
        }
        for observer in workspaceNotificationObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }
        appNotificationObservers.removeAll()
        workspaceNotificationObservers.removeAll()
    }

    private func createWindows(for screens: [NSScreen]) {
        windows.forEach { $0.close() }
        windows.removeAll(keepingCapacity: true)

        for screen in screens {
            let window = BlackoutWindow(screen: screen, level: desiredWindowLevel)
            window.makeKeyAndOrderFront(nil)
            windows.append(window)
        }
    }

    private func installKeyboardMonitor() {
        let keyboardMask: NSEvent.EventTypeMask = [.keyDown, .keyUp, .flagsChanged, .systemDefined]

        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: keyboardMask) { [weak self] event in
            if event.type == .keyDown, event.keyCode == 53 {
                self?.quit()
            }
            return nil
        }
    }

    private func installPointerEventMonitors() {
        let clickMask: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        let motionMask: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged, .scrollWheel]

        localClickMonitor = NSEvent.addLocalMonitorForEvents(matching: clickMask) { [weak self] event in
            self?.quit()
            return nil
        }

        globalClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: clickMask) { [weak self] _ in
            self?.quit()
        }

        localMotionMonitor = NSEvent.addLocalMonitorForEvents(matching: motionMask) { [weak self] event in
            self?.requestCursorRehide()
            return event
        }

        globalMotionMonitor = NSEvent.addGlobalMonitorForEvents(matching: motionMask) { [weak self] _ in
            self?.requestCursorRehide()
        }
    }

    private func quit() {
        stopTopmostTimer()
        showCursorIfNeeded()
        NSApp.terminate(nil)
    }

    private func hideCursor() {
        guard !cursorHidden else { return }
        applyNSCursorOperations(nsCursorHideState.beginHiding())
        cursorHidden = true
        lastHardCursorHideAt = ProcessInfo.processInfo.systemUptime
        applyTransparentCursor()
        refreshCursorHidingOnActiveDisplays()
    }

    private func forceCursorHiddenIfNeeded() {
        guard cursorHidden, displayTransitionState.allowsReassertion else { return }
        let now = ProcessInfo.processInfo.systemUptime
        if nsCursorHideState.depth == 0 || now - lastHardCursorHideAt >= cursorHardRehideInterval {
            applyNSCursorOperations(nsCursorHideState.refreshHiding())
            refreshCursorHidingOnActiveDisplays()
            lastHardCursorHideAt = now
        } else {
            hideCursorOnNewActiveDisplays()
        }
        applyTransparentCursor()
    }

    private func showCursorIfNeeded() {
        guard cursorHidden else { return }
        showCursorOnTrackedDisplays()
        displayCursorHideStates.removeAll()
        NSCursor.arrow.set()
        applyNSCursorOperations(nsCursorHideState.stopHiding())
        lastHardCursorHideAt = 0
        cursorHidden = false
    }

    private func applyPresentationOptions() {
        // Keep the menu bar and dock hidden while blocking common keyboard-driven app switching.
        NSApp.presentationOptions = [.hideDock, .hideMenuBar, .disableProcessSwitching, .disableHideApplication, .disableForceQuit]
    }

    private func startTopmostTimer() {
        topmostTimer?.invalidate()
        let timer = Timer(timeInterval: topmostInterval, repeats: true) { [weak self] _ in
            self?.reassertTopmost()
        }
        RunLoop.main.add(timer, forMode: .common)
        topmostTimer = timer
    }

    private func stopTopmostTimer() {
        topmostTimer?.invalidate()
        topmostTimer = nil
    }

    private func reassertTopmost() {
        guard displayTransitionState.allowsReassertion else { return }
        applyPresentationOptions()
        forceCursorHiddenIfNeeded()
        for window in windows {
            if let screen = window.screen {
                window.setFrame(screen.frame, display: true)
            }
            window.level = desiredWindowLevel
            window.orderFrontRegardless()
        }
        NSApp.activate(ignoringOtherApps: true)
    }

    private func requestCursorRehide() {
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastCursorRehideAt >= cursorRehideThrottle else { return }
        lastCursorRehideAt = now
        forceCursorHiddenIfNeeded()
    }

    private func scheduleInitialCursorRehide() {
        let delays: [TimeInterval] = [0.05, 0.15, 0.35, 0.7, 1.2]
        for delay in delays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.forceCursorHiddenIfNeeded()
            }
        }
    }

    private func installReassertionObservers() {
        let notificationCenter = NotificationCenter.default
        let workspaceCenter = NSWorkspace.shared.notificationCenter

        let appDidResignObserver = notificationCenter.addObserver(
            forName: NSApplication.didResignActiveNotification,
            object: NSApp,
            queue: .main
        ) { [weak self] _ in
            self?.reassertTopmost()
        }

        let appDidBecomeObserver = notificationCenter.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: NSApp,
            queue: .main
        ) { [weak self] _ in
            self?.reassertTopmost()
        }

        let screenParamsObserver = notificationCenter.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: NSApp,
            queue: .main
        ) { [weak self] _ in
            self?.beginDisplayReconfiguration()
        }

        let spaceObserver = workspaceCenter.addObserver(
            forName: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.reassertTopmost()
        }

        let screensDidWakeObserver = workspaceCenter.addObserver(
            forName: NSWorkspace.screensDidWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreensDidWake()
        }

        let screensDidSleepObserver = workspaceCenter.addObserver(
            forName: NSWorkspace.screensDidSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreensDidSleep()
        }

        let sessionDidBecomeActiveObserver = workspaceCenter.addObserver(
            forName: NSWorkspace.sessionDidBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.reassertTopmost()
        }

        appNotificationObservers = [appDidResignObserver, appDidBecomeObserver, screenParamsObserver]
        workspaceNotificationObservers = [
            spaceObserver,
            screensDidWakeObserver,
            screensDidSleepObserver,
            sessionDidBecomeActiveObserver,
        ]
    }

    private func beginDisplayReconfiguration() {
        stopTopmostTimer()
        let generation = displayTransitionState.beginReconfiguration()
        scheduleDisplayRebuild(generation: generation)
    }

    private func handleScreensDidSleep() {
        stopTopmostTimer()
        displayTransitionState.screensDidSleep()
    }

    private func handleScreensDidWake() {
        stopTopmostTimer()
        let generation = displayTransitionState.screensDidWake()
        scheduleDisplayRebuild(generation: generation)
    }

    private func scheduleDisplayRebuild(generation: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + displayRebuildDelay) { [weak self] in
            self?.finishDisplayRebuild(generation: generation)
        }
    }

    private func finishDisplayRebuild(generation: Int) {
        guard displayTransitionState.permitsRebuild(generation: generation) else { return }
        let screens = activeScreens()
        guard !screens.isEmpty else { return }

        createWindows(for: screens)
        guard displayTransitionState.finishRebuild(generation: generation) else { return }
        startTopmostTimer()
        reassertTopmost()
    }

    private func applyTransparentCursor() {
        transparentCursor.set()
    }

    private func applyNSCursorOperations(_ operations: CursorHideOperations) {
        for _ in 0..<operations.showCount {
            NSCursor.unhide()
        }
        for _ in 0..<operations.hideCount {
            NSCursor.hide()
        }
    }

    private func activeDisplayIDs() -> [CGDirectDisplayID] {
        var displayCount: UInt32 = 0
        guard CGGetActiveDisplayList(0, nil, &displayCount) == .success, displayCount > 0 else {
            return []
        }

        var displayIDs = [CGDirectDisplayID](repeating: 0, count: Int(displayCount))
        guard CGGetActiveDisplayList(displayCount, &displayIDs, &displayCount) == .success else {
            return []
        }
        return Array(displayIDs.prefix(Int(displayCount)))
    }

    private func activeScreens() -> [NSScreen] {
        let activeDisplayIDs = Set(activeDisplayIDs())
        return NSScreen.screens.filter { screen in
            guard let screenNumber = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
                return false
            }
            return activeDisplayIDs.contains(CGDirectDisplayID(screenNumber.uint32Value))
        }
    }

    private func refreshCursorHidingOnActiveDisplays() {
        updateDisplayCursorHiding(refreshExistingDisplays: true)
    }

    private func hideCursorOnNewActiveDisplays() {
        updateDisplayCursorHiding(refreshExistingDisplays: false)
    }

    private func updateDisplayCursorHiding(refreshExistingDisplays: Bool) {
        let activeDisplays = Set(activeDisplayIDs())

        let inactiveDisplays = displayCursorHideStates.keys.filter { !activeDisplays.contains($0) }
        for displayID in inactiveDisplays {
            displayCursorHideStates.removeValue(forKey: displayID)
        }

        for displayID in activeDisplays {
            var state = displayCursorHideStates[displayID] ?? CursorHideState()
            let operations = refreshExistingDisplays ? state.refreshHiding() : state.beginHiding()
            applyDisplayCursorOperations(operations, displayID: displayID)

            if state.depth > 0 {
                displayCursorHideStates[displayID] = state
            } else {
                displayCursorHideStates.removeValue(forKey: displayID)
            }
        }
    }

    private func showCursorOnTrackedDisplays() {
        let activeDisplays = Set(activeDisplayIDs())
        for displayID in Array(displayCursorHideStates.keys) {
            if activeDisplays.contains(displayID) {
                showCursor(on: displayID)
            } else {
                displayCursorHideStates.removeValue(forKey: displayID)
            }
        }
    }

    private func showCursor(on displayID: CGDirectDisplayID) {
        guard var state = displayCursorHideStates[displayID] else { return }
        applyDisplayCursorOperations(state.stopHiding(), displayID: displayID)
        displayCursorHideStates.removeValue(forKey: displayID)
    }

    private func applyDisplayCursorOperations(_ operations: CursorHideOperations, displayID: CGDirectDisplayID) {
        for _ in 0..<operations.showCount {
            _ = CGDisplayShowCursor(displayID)
        }
        for _ in 0..<operations.hideCount {
            _ = CGDisplayHideCursor(displayID)
        }
    }
}
