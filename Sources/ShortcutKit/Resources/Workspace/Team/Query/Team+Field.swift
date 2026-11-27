import Foundation

extension Team {
    /// The fields of a team that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Team.ID>("id")
        public static let appURL = FieldDescriptor<Field, URL>("app_url")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let cardAgingMode = FieldDescriptor<Field, CardAgingMode?>("card_aging_mode")
        public static let cardAgingThresholdDays = FieldDescriptor<Field, Int?>("card_aging_threshold_days")
        public static let color = FieldDescriptor<Field, String?>("color")
        public static let colorKey = FieldDescriptor<Field, ColorKey?>("color_key")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let defaultWorkflow = FieldDescriptor<Field, Workflow.Slim?>("default_workflow")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let members = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("members")
        public static let mentionName = FieldDescriptor<Field, String?>("mention_name")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let workflows = FieldDescriptor<Field, EmbeddedList<Workflow.Slim>>("workflows")
    }
}
