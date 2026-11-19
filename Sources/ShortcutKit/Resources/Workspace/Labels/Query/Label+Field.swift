import Foundation

extension Label {
    /// The fields of a label that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Label.ID>("id")
        public static let appURL = FieldDescriptor<Field, URL>("app_url")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let color = FieldDescriptor<Field, String?>("color")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let epics = FieldDescriptor<Field, EmbeddedList<Epic.Slim>>("epics")
        public static let externalID = FieldDescriptor<Field, String?>("external_id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
