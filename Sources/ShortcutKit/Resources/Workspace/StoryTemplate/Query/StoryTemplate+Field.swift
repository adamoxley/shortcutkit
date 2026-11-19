import Foundation

extension StoryTemplate {
    /// The fields of a story template that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, StoryTemplate.ID>("id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
