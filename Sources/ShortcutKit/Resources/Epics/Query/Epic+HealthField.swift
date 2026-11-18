import Foundation

extension Epic.Health {
    /// The fields of a health update that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Epic.Health.ID>("id")
        public static let status = FieldDescriptor<Field, Status>("status")
        public static let text = FieldDescriptor<Field, String?>("text")
        public static let author = FieldDescriptor<Field, Member.Slim>("author")
        public static let objective = FieldDescriptor<Field, Objective.Slim?>("objective")
        public static let epic = FieldDescriptor<Field, Epic.Slim?>("epic")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
    }
}
