import Foundation

extension Workflow {
    /// A workflow with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `description` nullable, so it is the only optional property. The spec's workflow has no `uri`. A response that leaves any other
    /// field out fails to decode. The embedded lists hold the first few items only: read a list's total for the count,
    /// or list the states with ``Workflows/ByID/states``.
    ///
    /// The request names every field in ``Workflow/Field``.
    @Entity(Workflow.Field.self)
    public struct Full: Equatable {
        /// The workflow's identifier.
        public let id: Workflow.ID

        /// The workflow's name.
        public let name: String

        /// The workflow's description, or `nil` when it has none.
        public let description: String?

        /// Whether an owner is assigned automatically when an unowned story is started.
        public let autoAssignOwner: Bool

        /// The state a new story in the workflow starts in.
        public let defaultWorkflowState: WorkflowState.Slim

        /// When the workflow was made.
        public let createdAt: Date

        /// When the workflow was last changed.
        public let updatedAt: Date

        /// The teams that use the workflow.
        public let teams: EmbeddedList<Team.Slim>

        /// The workflow's states.
        public let workflowStates: EmbeddedList<WorkflowState.Slim>
    }
}
