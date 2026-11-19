import Foundation

extension StoryLink {
    /// The fields of a story link that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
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
