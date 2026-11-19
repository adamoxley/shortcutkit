import Foundation

extension LinkedFile {
    /// The fields of a linked file that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, LinkedFile.ID>("id")
        public static let contentType = FieldDescriptor<Field, String?>("content_type")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let description = FieldDescriptor<Field, String?>("description")
        public static let mentionedMembers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("mentioned_members")
        public static let mentionedTeams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("mentioned_teams")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let size = FieldDescriptor<Field, Int?>("size")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let thumbnailURL = FieldDescriptor<Field, URL?>("thumbnail_url")
        public static let type = FieldDescriptor<Field, String>("type")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uploader = FieldDescriptor<Field, Member.Slim>("uploader")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let url = FieldDescriptor<Field, URL>("url")
    }
}
