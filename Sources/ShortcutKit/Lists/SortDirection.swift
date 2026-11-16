/// Which way a list is sorted.
public enum SortDirection: Sendable, Hashable {
    case ascending
    case descending

    /// The value the API uses for `order_dir`.
    var queryValue: String {
        switch self {
        case .ascending: "asc"
        case .descending: "desc"
        }
    }
}
