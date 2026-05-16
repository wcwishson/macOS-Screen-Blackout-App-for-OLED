struct CursorHideOperations: Equatable {
    var hideCount: Int = 0
    var showCount: Int = 0

    static let none = CursorHideOperations()
}

struct CursorHideState: Equatable {
    private(set) var depth = 0

    mutating func beginHiding() -> CursorHideOperations {
        guard depth == 0 else { return .none }
        depth = 1
        return CursorHideOperations(hideCount: 1)
    }

    mutating func refreshHiding() -> CursorHideOperations {
        guard depth > 0 else {
            return beginHiding()
        }

        let operations = CursorHideOperations(hideCount: 1, showCount: depth)
        depth = 1
        return operations
    }

    mutating func stopHiding() -> CursorHideOperations {
        guard depth > 0 else { return .none }

        let operations = CursorHideOperations(showCount: depth)
        depth = 0
        return operations
    }
}
