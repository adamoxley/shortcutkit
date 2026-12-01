import Foundation

extension Doc {
    /// The fields of a doc that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Doc.ID>("id")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let collections = FieldDescriptor<Field, EmbeddedList<Collection.Slim>>("collections")
        public static let contentHTML = FieldDescriptor<Field, String?>("content_html")
        public static let contentMarkdown = FieldDescriptor<Field, String?>("content_markdown")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let creator = FieldDescriptor<Field, Member.Slim>("creator")
        public static let followers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("followers")
        public static let title = FieldDescriptor<Field, String?>("title")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
