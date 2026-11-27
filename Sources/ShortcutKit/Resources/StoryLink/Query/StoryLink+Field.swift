import Foundation

extension StoryLink {
    /// The fields of a story link that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, StoryLink.ID>("id")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let object = FieldDescriptor<Field, Story.Slim>("object")
        public static let subject = FieldDescriptor<Field, Story.Slim>("subject")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let verb = FieldDescriptor<Field, StoryLink.Verb>("verb")
    }
}
