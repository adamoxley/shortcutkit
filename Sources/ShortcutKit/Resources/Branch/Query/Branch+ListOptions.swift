import Foundation

extension Branch {
    /// The fields a list of branches can be ordered by.
    public enum OrderField: String, OrderableField {
        case name
        case updatedAt = "updated_at"
    }

    /// Whether a list of branches includes deleted ones. The raw value is what the API uses for `filter`.
    public enum DeletedFilter: String, Sendable, Hashable {
        /// Leaves deleted branches out. This is what the API does when no filter is sent.
        case exclude = "exclude_deleted"

        /// Includes deleted branches.
        case include = "include_deleted"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
