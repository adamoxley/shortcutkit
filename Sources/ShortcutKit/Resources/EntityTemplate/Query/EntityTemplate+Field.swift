import Foundation

extension EntityTemplate {
    /// The fields of an entity template that a call can ask for.
    ///
    /// The API lets a call ask for `story_contents` as a whole only, not for a part of it.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, EntityTemplate.ID>("id")
        public static let author = FieldDescriptor<Field, Member.Slim?>("author")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let lastUsedAt = FieldDescriptor<Field, Date>("last_used_at")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let storyContents = FieldDescriptor<Field, EntityTemplate.StoryContents>("story_contents")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
