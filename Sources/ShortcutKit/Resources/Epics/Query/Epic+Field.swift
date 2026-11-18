import Foundation

extension Epic {
    /// The fields of an epic that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Epic.ID>("id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let epicState = FieldDescriptor<Field, Epic.State.Slim>("epic_state")
        public static let healths = FieldDescriptor<Field, EmbeddedList<Epic.Health.Slim>>("healths")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let owners = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("owners")
        public static let followers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("followers")
        public static let comments = FieldDescriptor<Field, EmbeddedList<Comment.Slim>>("comments")
        public static let objectives = FieldDescriptor<Field, EmbeddedList<Objective.Slim>>("objectives")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let completedAt = FieldDescriptor<Field, Date?>("completed_at")
        public static let appURL = FieldDescriptor<Field, URL>("app_url")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let started = FieldDescriptor<Field, Bool>("started")
        public static let completed = FieldDescriptor<Field, Bool>("completed")
        public static let deadline = FieldDescriptor<Field, Date?>("deadline")
        public static let plannedStartDate = FieldDescriptor<Field, Date?>("planned_start_date")
        public static let startedAt = FieldDescriptor<Field, Date?>("started_at")
        public static let requester = FieldDescriptor<Field, Member.Slim?>("requester")
        public static let labels = FieldDescriptor<Field, EmbeddedList<Label.Slim>>("labels")
        public static let teams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("teams")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let externalID = FieldDescriptor<Field, String?>("external_id")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let startedAtOverride = FieldDescriptor<Field, Date?>("started_at_override")
        public static let completedAtOverride = FieldDescriptor<Field, Date?>("completed_at_override")
        public static let mentionedMembers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("mentioned_members")
        public static let mentionedTeams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("mentioned_teams")
    }
}
