import Foundation

extension WorkflowState {
    /// The fields of a workflow state that a call can ask for.
    ///
    /// A field the API allows to be null has an optional value type.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, WorkflowState.ID>("id")
        public static let color = FieldDescriptor<Field, String?>("color")
        public static let createdAt = FieldDescriptor<Field, Date>("created_at")
        public static let description = FieldDescriptor<Field, String>("description")
        public static let name = FieldDescriptor<Field, String>("name")
        public static let numStories = FieldDescriptor<Field, Int>("num_stories")
        public static let numStoryTemplates = FieldDescriptor<Field, Int>("num_story_templates")
        public static let position = FieldDescriptor<Field, Int>("position")
        public static let type = FieldDescriptor<Field, WorkflowState.Kind>("type")
        public static let updatedAt = FieldDescriptor<Field, Date>("updated_at")
        public static let verb = FieldDescriptor<Field, String?>("verb")
        public static let workflow = FieldDescriptor<Field, Workflow.Slim>("workflow")
        public static let uri = FieldDescriptor<Field, URL>("uri")
        public static let workflowName = FieldDescriptor<Field, String>("workflow_name")
    }
}
