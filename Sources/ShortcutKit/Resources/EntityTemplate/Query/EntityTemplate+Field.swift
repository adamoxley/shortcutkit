import Foundation

extension EntityTemplate {
    /// The fields of an entity template that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. The API lets a call ask for `story_contents` as a
    /// whole only, not for a part of it.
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
