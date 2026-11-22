import Foundation

extension LinkedFile {
    /// The fields a list of linked files can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }
}
