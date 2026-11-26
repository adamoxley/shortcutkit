import Foundation

/// A state in a workflow, such as To Do or Done.
public enum WorkflowState {
    /// The identifier of a workflow state. The API's workflow state ids are 64-bit integers.
    public typealias ID = Identifier<WorkflowState, Int>

    /// A short form of a workflow state, which other resources embed, such as a story's workflow state.
    ///
    /// Every property is required, so a slim workflow state that leaves one out fails to decode, and so does the item
    /// that holds it.
    @Entity(WorkflowState.Field.self)
    public struct Slim: Hashable {
        /// The workflow state's identifier.
        public let id: WorkflowState.ID

        /// The workflow state's name.
        public let name: String

        /// The name of the workflow the state belongs to.
        public let workflowName: String

        /// The address of the workflow state in the API.
        public let uri: URL

        public init(id: WorkflowState.ID, name: String, workflowName: String, uri: URL) {
            self.id = id
            self.name = name
            self.workflowName = workflowName
            self.uri = uri
        }
    }
}
