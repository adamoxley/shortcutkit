import Foundation

extension Epic.State {
    /// The fields of an epic workflow state that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Epic.State.ID>("id")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let color = FieldDescriptor<Field, String?>("color")
        public static let position = FieldDescriptor<Field, Int>("position")
        public static let type = FieldDescriptor<Field, Kind>("type")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
    }
}
