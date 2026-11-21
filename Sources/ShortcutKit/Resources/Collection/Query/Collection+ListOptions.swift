import Foundation

extension Collection {
    /// The fields a list of collections can be ordered by.
    public enum OrderField: String, OrderableField {
        case name
        case createdAt = "created_at"
    }

    /// Which collections a list includes. The raw value is what the API uses for `filter`.
    public enum Filter: String, Sendable, Hashable {
        /// Leaves archived collections out. This is what the API does when no filter is sent.
        case excludeArchived = "exclude_archived"

        /// Includes archived collections.
        case includeArchived = "include_archived"

        /// Only the collections the current member has favorited.
        case favorited = "favorited"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
