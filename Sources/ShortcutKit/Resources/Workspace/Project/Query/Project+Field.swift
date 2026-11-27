import Foundation

extension Project {
    /// The fields of a project that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Project.ID>("id")
        public static let abbreviation = FieldDescriptor<Field, String?>("abbreviation")
        public static let appURL = FieldDescriptor<Field, URL>("app_url")
        public static let archived = FieldDescriptor<Field, Bool>("archived")
        public static let color = FieldDescriptor<Field, String?>("color")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let daysToThermometer = FieldDescriptor<Field, Int?>("days_to_thermometer")
        public static let description = FieldDescriptor<Field, String?>("description")
        public static let externalID = FieldDescriptor<Field, String?>("external_id")
        public static let followers = FieldDescriptor<Field, EmbeddedList<Member.Slim>>("followers")
        public static let iterationLength = FieldDescriptor<Field, Int>("iteration_length")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let showThermometer = FieldDescriptor<Field, Bool>("show_thermometer")
        public static let startTime = FieldDescriptor<Field, Date?>("start_time")
        public static let stories = FieldDescriptor<Field, EmbeddedList<Story.Slim>>("stories")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let workflow = FieldDescriptor<Field, Workflow.Slim?>("workflow")
    }
}
