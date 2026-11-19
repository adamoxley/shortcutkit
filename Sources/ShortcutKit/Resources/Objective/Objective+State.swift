extension Objective {
    /// Where an objective is, from the spec's `state`.
    public enum State: String, Hashable, Sendable, Codable {
        case toDo = "to do"
        case inProgress = "in progress"
        case done
    }
}
