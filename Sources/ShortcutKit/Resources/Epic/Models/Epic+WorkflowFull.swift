import Foundation

extension Epic.Workflow {
    /// The epic workflow in full. None of its properties is optional, because the API never sends null for one, and a
    /// response that leaves any field out fails to decode.
    ///
    /// The workflow has no slim form. The embedded `states` list holds the first few states only: read its total for
    /// the count, and list the states with ``EpicWorkflow/states`` for all of them.
    @Entity(Epic.Workflow.Field.self)
    public struct Full: Equatable {
        /// The workflow's identifier.
        public let id: Epic.Workflow.ID

        /// The state a new epic starts in.
        public let defaultEpicState: Epic.State.Slim

        /// The workflow's states.
        public let epicStates: EmbeddedList<Epic.State.Full>

        /// When the workflow was created.
        public let createdAt: Date

        /// When the workflow last changed.
        public let updatedAt: Date
    }
}
