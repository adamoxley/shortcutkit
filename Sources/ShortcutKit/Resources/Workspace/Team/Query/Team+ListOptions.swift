import Foundation

extension Team {
    /// The fields a list of teams can be ordered by.
    public enum OrderField: String, OrderableField {
        case name
        case updatedAt = "updated_at"
    }

    /// Whether a list of teams includes archived ones. The raw value is what the API uses for `filter`.
    public enum ArchivedFilter: String, Sendable, Hashable {
        /// Leaves archived teams out. This is what the API does when no filter is sent.
        case exclude = "exclude_archived"

        /// Includes archived teams.
        case include = "include_archived"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
