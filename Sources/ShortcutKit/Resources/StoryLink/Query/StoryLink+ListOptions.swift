import Foundation

extension StoryLink {
    /// The fields a list of story links can be ordered by.
    public enum OrderField: String, OrderableField {
        case updatedAt = "updated_at"
    }
}
