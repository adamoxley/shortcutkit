import Foundation

extension Epic.Workflow {
    /// The epic workflow with every field the API describes. None is optional, because the V4 spec allows null for
    /// none of them. A response that leaves any field out fails to decode.
    ///
    /// The workflow has no slim form in the API. The request names every field in ``Epic/Workflow/Field``. The
    /// embedded `states` list holds the first few states only: read its total for the count, and list the states with
    /// ``EpicWorkflow/states`` for all of them.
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
