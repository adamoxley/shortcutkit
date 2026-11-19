import Foundation

extension Commit {
    /// The fields of a commit that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Commit.ID>("id")
        public static let author = FieldDescriptor<Field, Member.Slim?>("author")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let externalURL = FieldDescriptor<Field, String>("external_url")
        public static let hash = FieldDescriptor<Field, String>("hash")
        public static let message = FieldDescriptor<Field, String>("message")
        public static let repository = FieldDescriptor<Field, Repository.Slim>("repository")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let timestamp = FieldDescriptor<Field, Date>("timestamp")
        public static let updatedAt = FieldDescriptor<Field, Date?>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
