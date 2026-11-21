import Foundation

extension Workflow {
    /// A workflow's own fields, without its embedded lists. It is what the workflow routes return by default.
    ///
    /// This is not ``Slim``, the form other resources embed: the spec's `Workflow` has no `uri`, which `Slim` needs, so
    /// a request for `Slim` fields could not be answered. The V4 spec marks `description` nullable, so it is the only
    /// optional property.
    @Entity(Workflow.Field.self)
    public struct Summary: Hashable {
        /// The workflow's identifier.
        public let id: Workflow.ID

        /// The workflow's name.
        public let name: String

        /// The workflow's description, or `nil` when it has none.
        public let description: String?

        /// Whether an owner is assigned automatically when an unowned story is started.
        public let autoAssignOwner: Bool

        /// When the workflow was made.
        public let createdAt: Date

        /// When the workflow was last changed.
        public let updatedAt: Date
    }
}
