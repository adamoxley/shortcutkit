extension Epic {
    /// How a list of epics is ordered. The API orders by when an epic last changed.
    public enum Order: Sendable, Hashable {
        /// By `updated_at`, in the given direction.
        case updatedAt(SortDirection)
    }

    /// Whether a list of epics includes archived ones.
    public enum ArchivedFilter: Sendable, Hashable {
        /// Leaves archived epics out. This is what the API does when no filter is sent.
        case exclude

        /// Includes archived epics.
        case include

        /// The value the API uses for `filter`.
        var queryValue: String {
            switch self {
            case .exclude: "exclude_archived"
            case .include: "include_archived"
            }
        }
    }
}
