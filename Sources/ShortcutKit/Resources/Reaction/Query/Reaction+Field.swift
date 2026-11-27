import Foundation

extension Reaction {
    /// The fields of a reaction that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Reaction.ID>("id")
        public static let author = FieldDescriptor<Field, Member.Slim>("author")
        public static let comment = FieldDescriptor<Field, Comment.Slim>("comment")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let emoji = FieldDescriptor<Field, String>("emoji")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
