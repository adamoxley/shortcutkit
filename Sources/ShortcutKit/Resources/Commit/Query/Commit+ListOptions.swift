import Foundation

extension Commit {
    /// The fields a list of commits can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }
}
