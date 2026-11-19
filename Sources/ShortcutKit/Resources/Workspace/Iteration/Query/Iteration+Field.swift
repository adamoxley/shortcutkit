import Foundation

extension Iteration {
    /// The fields of an iteration that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Iteration.ID>("id")
        public static let appURL = FieldDescriptor<Field, URL>("app_url")
        public static let associatedTeams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("associated_teams")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let description = FieldDescriptor<Field, String?>("description")
        public static let endDate = FieldDescriptor<Field, String>("end_date")
        public static let followers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("followers")
        public static let labels = FieldDescriptor<Field, EmbeddedList<Label.Slim>>("labels")
        public static let mentionedMembers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("mentioned_members")
        public static let mentionedTeams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("mentioned_teams")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let startDate = FieldDescriptor<Field, String>("start_date")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let teams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("teams")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
