import Foundation

extension CustomField {
    /// The fields of a custom field that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, CustomField.ID>("id")
        public static let canonicalName = FieldDescriptor<Field, String?>("canonical_name")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let description = FieldDescriptor<Field, String?>("description")
        public static let enabled = FieldDescriptor<Field, Bool>("enabled")
        public static let fieldType = FieldDescriptor<Field, String>("field_type")
        public static let fixedPosition = FieldDescriptor<Field, Bool>("fixed_position")
        public static let iconSetIdentifier = FieldDescriptor<Field, String?>("icon_set_identifier")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let position = FieldDescriptor<Field, Int?>("position")
        public static let storyTypes = FieldDescriptor<Field, [Story.Kind]?>("story_types")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let values = FieldDescriptor<Field, [CustomFieldValue.Full]?>("values")
    }
}
