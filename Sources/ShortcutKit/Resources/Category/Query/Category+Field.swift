import Foundation

extension Category {
    /// The fields of a category that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Category.ID>("id")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let color = FieldDescriptor<Field, String?>("color")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let externalID = FieldDescriptor<Field, String?>("external_id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
