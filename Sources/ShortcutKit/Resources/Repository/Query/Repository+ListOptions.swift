import Foundation

extension Repository {
    /// The fields a list of repositories can be ordered by.
    public enum OrderField: String, OrderableField {
        case name
        case updatedAt = "updated_at"
    }
}
