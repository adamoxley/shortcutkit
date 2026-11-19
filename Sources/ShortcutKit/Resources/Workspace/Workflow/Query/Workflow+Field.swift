import Foundation

extension Workflow {
    /// The fields of a workflow that a call can ask for.
    ///
    /// Each descriptor holds the API's name for the field and the type of its value, and the models decode with them,
    /// so what is requested and what is read cannot drift apart. A field the API allows to be null has an optional
    /// value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Workflow.ID>("id")
        public static let autoAssignOwner = FieldDescriptor<Field, Bool>("auto_assign_owner")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let defaultWorkflowState = FieldDescriptor<Field, WorkflowState.Slim>("default_workflow_state")
        public static let description = FieldDescriptor<Field, String?>("description")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let teams = FieldDescriptor<Field, EmbeddedList<Team.Slim>>("teams")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let workflowStates = FieldDescriptor<Field, EmbeddedList<WorkflowState.Slim>>("workflow_states")
        public static let uri = FieldDescriptor<Field, URL>("uri")
    }
}
