import Foundation

extension Objective {
    /// The fields of an objective that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Objective.ID>("id")
        public static let appURL = FieldDescriptor<Field, URL>("app_url")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let categories = FieldDescriptor<Field, [Category.Slim]>("categories")
        public static let completed = FieldDescriptor<Field, Bool>("completed")
        public static let completedAt = FieldDescriptor<Field, Date?>("completed_at")
        public static let completedAtOverride = FieldDescriptor<Field, Date?>("completed_at_override")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let epics = FieldDescriptor<Field, EmbeddedList<Epic.Slim>>("epics")
        public static let healths = FieldDescriptor<Field, EmbeddedList<Epic.Health.Slim>>("healths")
        public static let keyResults = FieldDescriptor<Field, EmbeddedList<KeyResult.Slim>>("key_results")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let owners = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("owners")
        public static let started = FieldDescriptor<Field, Bool>("started")
        public static let startedAt = FieldDescriptor<Field, Date?>("started_at")
        public static let startedAtOverride = FieldDescriptor<Field, Date?>("started_at_override")
        public static let state = FieldDescriptor<Field, State>("state")
        public static let teams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("teams")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
