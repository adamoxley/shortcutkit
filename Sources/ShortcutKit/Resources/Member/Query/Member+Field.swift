import Foundation

extension Member {
    /// The fields of a member that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Member.ID>("id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let mentionName = FieldDescriptor<Field, String>("mention_name")
        public static let emailAddress = FieldDescriptor<Field, String?>("email_address")
        public static let role = FieldDescriptor<Field, Role>("role")
        public static let disabled = FieldDescriptor<Field, Bool>("disabled")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let teams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("teams")
        public static let agent = FieldDescriptor<Field, Member.Agent?>("agent")
    }
}
