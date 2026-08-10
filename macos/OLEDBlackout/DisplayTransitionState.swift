struct DisplayTransitionState: Equatable {
    private(set) var generation = 0
    private(set) var isSleeping = false
    private(set) var rebuildPending = false

    var allowsReassertion: Bool {
        !isSleeping && !rebuildPending
    }

    mutating func beginReconfiguration() -> Int {
        generation += 1
        rebuildPending = true
        return generation
    }

    mutating func screensDidSleep() {
        generation += 1
        isSleeping = true
        rebuildPending = false
    }

    mutating func screensDidWake() -> Int {
        isSleeping = false
        return beginReconfiguration()
    }

    func permitsRebuild(generation expectedGeneration: Int) -> Bool {
        !isSleeping && rebuildPending && generation == expectedGeneration
    }

    mutating func finishRebuild(generation expectedGeneration: Int) -> Bool {
        guard permitsRebuild(generation: expectedGeneration) else { return false }
        rebuildPending = false
        return true
    }
}
