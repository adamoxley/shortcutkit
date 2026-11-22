import Foundation

extension CustomField {
    /// The fields a list of custom fields can be ordered by.
    public enum OrderField: String, OrderableField {
        case name
        case updatedAt = "updated_at"
    }
}
