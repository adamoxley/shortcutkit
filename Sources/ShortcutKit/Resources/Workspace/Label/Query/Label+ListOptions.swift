import Foundation

extension Label {
    /// The fields a list of labels can be ordered by.
    public enum OrderField: String, OrderableField {
        case name
        case updatedAt = "updated_at"
        case createdAt = "created_at"
    }

    /// Whether a list of labels includes archived ones. The raw value is what the API uses for `filter`.
    public enum ArchivedFilter: String, Sendable, Hashable {
        /// Leaves archived labels out. This is what the API does when no filter is sent.
        case exclude = "exclude_archived"

        /// Includes archived labels.
        case include = "include_archived"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
