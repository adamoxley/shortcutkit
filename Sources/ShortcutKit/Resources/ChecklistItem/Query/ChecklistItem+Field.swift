import Foundation

extension ChecklistItem {
    /// The fields of a checklist item that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, ChecklistItem.ID>("id")
        public static let completed = FieldDescriptor<Field, Bool>("completed")
        public static let completedAt = FieldDescriptor<Field, Date?>("completed_at")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let externalID = FieldDescriptor<Field, String?>("external_id")
        public static let mentionedMembers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("mentioned_members")
        public static let mentionedTeams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("mentioned_teams")
        public static let position = FieldDescriptor<Field, Int>("position")
        public static let story = FieldDescriptor<Field, Story.Slim>("story")
        public static let updatedAt = FieldDescriptor<Field, Date?>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
