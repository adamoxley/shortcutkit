import Foundation

extension WorkflowState {
    /// A workflow state in full.
    ///
    /// The API can send null for `color` and `verb`, so they are the only optional properties. A response that leaves
    /// any other field out fails to decode.
    ///
    /// The API's workflow state has no `uri` or `workflow_name`, so the request names the other fields in
    /// ``WorkflowState/Field``.
    @Entity(WorkflowState.Field.self)
    public struct Full: Equatable {
        /// The state's identifier.
        public let id: WorkflowState.ID

        /// The state's name.
        public let name: String

        /// What sort of stories belong in the state.
        public let description: String

        /// What type of state it is.
        public let type: WorkflowState.Kind

        /// The state's position in its workflow, starting at 0 on the left.
        public let position: Int

        /// The state's color, or `nil` when it has none.
        public let color: String?

        /// The verb that moves a story to the state when it appears in a VCS commit, or `nil` when there is none.
        public let verb: String?

        /// How many stories are in the state.
        public let numStories: Int

        /// How many story templates use the state.
        public let numStoryTemplates: Int

        /// The workflow the state belongs to.
        public let workflow: Workflow.Slim

        /// When the state was made.
        public let createdAt: Date

        /// When the state was last changed.
        public let updatedAt: Date
    }
}
