import Foundation

extension Project {
    /// The fields a list of projects can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }

    /// Whether a list of projects includes archived ones. The raw value is what the API uses for `filter`.
    public enum ArchivedFilter: String, Sendable, Hashable {
        /// Leaves archived projects out. This is what the API does when no filter is sent.
        case exclude = "exclude_archived"

        /// Includes archived projects.
        case include = "include_archived"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
