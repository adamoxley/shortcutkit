import Foundation

extension Collection {
    /// The fields of a collection that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Collection.ID>("id")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let favorited = FieldDescriptor<Field, Bool>("favorited")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let parentCollection = FieldDescriptor<Field, Collection.Slim?>("parent_collection")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
