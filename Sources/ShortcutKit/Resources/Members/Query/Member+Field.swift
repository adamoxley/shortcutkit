import Foundation

extension Member {
    /// The fields of a member that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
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
    }
}
