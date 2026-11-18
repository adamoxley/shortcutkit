import Foundation

extension Epic.Workflow {
    /// The fields of the epic workflow that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. The workflow has no field the API allows to be null.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Epic.Workflow.ID>("id")
        public static let defaultEpicState = FieldDescriptor<Field, Epic.State.Slim>("default_epic_state")
        public static let epicStates = FieldDescriptor<Field, EmbeddedList<Epic.State.Full>>("epic_states")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
    }
}
