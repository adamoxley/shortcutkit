import Foundation

extension EpicComment {
    /// The fields of an epic comment that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Comment.ID?>("id")
        public static let text = FieldDescriptor<Field, String?>("text")
        public static let deleted = FieldDescriptor<Field, Bool>("deleted")
        public static let author = FieldDescriptor<Field, Member.Slim>("author")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let parentComment = FieldDescriptor<Field, Comment.Slim?>("parent_comment")
        public static let comments = FieldDescriptor<Field, EmbeddedList<Comment.Slim>>("comments")
        public static let epic = FieldDescriptor<Field, Epic.Slim>("epic")
        public static let appURL = FieldDescriptor<Field, URL?>("app_url")
        public static let uri = FieldDescriptor<Field, URL?>("uri")
        public static let externalID = FieldDescriptor<Field, String?>("external_id")
        public static let mentionedMembers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("mentioned_members")
        public static let mentionedTeams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("mentioned_teams")
    }

    /// The fields a list of an epic's comments, or of a comment's replies, can be ordered by.
    public enum OrderField: String, OrderableField {
        /// When each comment was last changed.
        case updatedAt = "updated_at"

        /// When each comment was made.
        case createdAt = "created_at"
    }
}
