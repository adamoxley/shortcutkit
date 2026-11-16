extension Epic.Health {
    /// How a list of an epic's health updates is ordered.
    public enum Order: Sendable, Hashable {
        /// By when each update was last changed, in the given direction.
        case updatedAt(SortDirection)

        /// By when each update was made, in the given direction.
        case createdAt(SortDirection)
    }
}
