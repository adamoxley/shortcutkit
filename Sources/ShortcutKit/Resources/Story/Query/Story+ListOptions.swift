import Foundation

extension Story {
    /// The fields a list of stories can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
        case createdAt = "created_at"
        case position
    }

    /// Whether a list of stories includes archived ones. The raw value is what the API uses for `filter`.
    public enum ArchivedFilter: String, Sendable, Hashable {
        /// Leaves archived stories out. This is what the API does when no filter is sent.
        case exclude = "exclude_archived"

        /// Includes archived stories.
        case include = "include_archived"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
