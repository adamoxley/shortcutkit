import Foundation

extension PullRequest {
    /// The fields a list of pull requests can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
        case createdAt = "created_at"
    }

    /// Whether a list of pull requests includes closed ones. The raw value is what the API uses for `filter`.
    public enum ClosedFilter: String, Sendable, Hashable {
        /// Leaves closed pull requests out. This is what the API does when no filter is sent.
        case exclude = "exclude_closed"

        /// Includes closed pull requests.
        case include = "include_closed"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
