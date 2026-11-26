import Foundation

extension CustomFieldValue {
    /// The fields a list of custom field values can be ordered by.
    public enum OrderField: String, OrderableField {
        case fieldName = "field_name"
    }

    /// The `filter` a list of custom field values accepts. The raw value is what the API uses for `filter`.
    public enum ListFilter: String, Sendable, Hashable {
        /// Lists every value. The spec does not say what is listed when no filter is sent.
        case all

        /// The `filter` query item.
        package var queryItem: URLQueryItem {
            URLQueryItem(name: "filter", value: rawValue)
        }
    }
}
