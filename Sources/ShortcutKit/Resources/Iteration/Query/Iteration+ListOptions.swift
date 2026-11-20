import Foundation

extension Iteration {
    /// The fields a list of iterations can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
        case startDate = "start_date"
    }

    /// The `filter` a list of iterations accepts. The raw value is what the API uses for `filter`.
    public enum ListFilter: String, Sendable, Hashable {
        /// Lists every iteration. The spec does not say what is listed when no filter is sent.
        case all

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
