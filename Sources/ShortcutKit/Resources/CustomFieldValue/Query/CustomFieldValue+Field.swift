import Foundation

extension CustomFieldValue {
    /// The fields of a custom field value that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, CustomFieldValue.ID>("id")
        public static let colorKey = FieldDescriptor<Field, CustomFieldValue.ColorKey?>("color_key")
        public static let enabled = FieldDescriptor<Field, Bool>("enabled")
        public static let field = FieldDescriptor<Field, CustomField.Slim>("field")

        /// The same field, for a value the API may return without it: a value read inside its own custom field has no
        /// `field`, because the field is the parent.
        public static let fieldIfPresent = FieldDescriptor<Field, CustomField.Slim?>("field")
        public static let position = FieldDescriptor<Field, Int>("position")
        public static let value = FieldDescriptor<Field, String>("value")
    }
}
