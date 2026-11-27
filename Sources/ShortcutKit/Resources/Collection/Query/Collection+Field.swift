import Foundation

extension Collection {
    /// The fields of a collection that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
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
