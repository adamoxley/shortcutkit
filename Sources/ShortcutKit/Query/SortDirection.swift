/// Which way a list is sorted. The raw value is what the API uses for `order_dir`.
public enum SortDirection: String, Sendable, Hashable {
    case ascending = "asc"
    case descending = "desc"
}
