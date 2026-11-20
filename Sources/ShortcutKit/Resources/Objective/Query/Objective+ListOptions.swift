import Foundation

extension Objective {
    /// The fields a list of objectives can be ordered by. The API orders by when an objective last changed.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }

    /// Whether a list of objectives includes archived ones. The raw value is what the API uses for `filter`.
    public enum ArchivedFilter: String, Sendable, Hashable {
        /// Leaves archived objectives out. This is what the API does when no filter is sent.
        case exclude = "exclude_archived"

        /// Includes archived objectives.
        case include = "include_archived"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
