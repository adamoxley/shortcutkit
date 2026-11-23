extension Search {
    /// A kind of entity the search can look through.
    public enum EntityType: String, Sendable, Hashable, CaseIterable {
        case epic
        case story
        case iteration
        case objective
        case doc
    }
}
