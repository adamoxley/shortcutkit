import Foundation

extension Epic.State {
    /// The fields of an epic workflow state that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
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
