import Foundation

@discardableResult
func expect(_ condition: @autoclosure () -> Bool, _ message: String) -> Bool {
    if !condition() {
        fputs("FAIL: \(message)\n", stderr)
        exit(1)
    }
    return true
}

@main
struct CursorHideStateTests {
    static func main() {
        var nsState = CursorHideState()
        var displayState = CursorHideState()

        let nsStart = nsState.beginHiding()
        let displayStart = displayState.beginHiding()
        expect(nsStart.hideCount == 1, "beginHiding hides NSCursor once")
        expect(displayStart.hideCount == 1, "beginHiding hides the display cursor once")
        expect(nsState.depth == 1, "NS hide depth starts at one")
        expect(displayState.depth == 1, "display hide depth starts at one")

        for _ in 0..<2_500 {
            let nsOps = nsState.refreshHiding()
            let displayOps = displayState.refreshHiding()
            expect(nsOps.showCount == 1, "refreshHiding balances one NSCursor hide before refreshing")
            expect(nsOps.hideCount == 1, "refreshHiding refreshes NSCursor hide once")
            expect(displayOps.showCount == 1, "refreshHiding balances one display hide before refreshing")
            expect(displayOps.hideCount == 1, "refreshHiding refreshes display hide once")
            expect(nsState.depth == 1, "NS hide depth must not grow during overnight reassertion")
            expect(displayState.depth == 1, "display hide depth must not grow during overnight reassertion")
        }

        let nsStop = nsState.stopHiding()
        let displayStop = displayState.stopHiding()
        expect(nsStop.showCount == 1, "stopHiding balances exactly one NSCursor hide")
        expect(displayStop.showCount == 1, "stopHiding balances exactly one display hide")
        expect(nsState.depth == 0, "NS hide depth ends at zero")
        expect(displayState.depth == 0, "display hide depth ends at zero")

        print("CursorHideStateTests passed")
    }
}
