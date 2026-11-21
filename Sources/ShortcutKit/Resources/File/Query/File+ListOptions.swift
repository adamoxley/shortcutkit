import Foundation

extension File {
    /// The fields a list of files can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }
}
