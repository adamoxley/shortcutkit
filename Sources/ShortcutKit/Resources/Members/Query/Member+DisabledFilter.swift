import Foundation

extension Member {
    /// Whether a list of members includes disabled ones. The raw value is what the API uses for `filter`.
    public enum DisabledFilter: String, Sendable, Hashable {
        /// Leaves disabled members out. This is what the API does when no filter is sent.
        case exclude = "exclude_disabled"

        /// Includes disabled members.
        case include = "include_disabled"

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
