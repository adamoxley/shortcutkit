extension Epic.State {
    /// How a list of epic states is ordered. The API orders by position in the workflow.
    public enum Order: Sendable, Hashable {
        /// By `position`, in the given direction.
        case position(SortDirection)
    }
}
