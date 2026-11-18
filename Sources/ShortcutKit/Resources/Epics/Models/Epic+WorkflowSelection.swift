import Foundation

extension Epic.Workflow {
    /// The epic workflow with the fields the caller chose.
    ///
    /// Every property but `id` is optional, because the fields are picked at run time with ``Shape/fields(_:)`` and the
    /// compiler cannot know which were asked for. A property is `nil` when it was not asked for. A field that was asked
    /// for is read as the spec says it is: the spec allows null for none of them, so a requested field that is missing
    /// or null throws ``ShortcutError/decoding(_:)``, as it does for ``Full``. For properties that are not optional,
    /// define your own model.
    public struct Selection: Identifiable, Equatable, Sendable, Decodable {
        /// The workflow's identifier. It is always asked for.
        public let id: Epic.Workflow.ID

        /// The state a new epic starts in.
        public let defaultState: Epic.State.Slim?

        /// The workflow's states.
        public let states: EmbeddedList<Epic.State.Full>?

        /// When the workflow was created.
        public let createdAt: Date?

        /// When the workflow last changed.
        public let updatedAt: Date?

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.Workflow.ID.self, forKey: .id)
            defaultState = try container.selected(.defaultState)
            states = try container.selected(.states)
            createdAt = try container.selected(.createdAt)
            updatedAt = try container.selected(.updatedAt)
        }
    }
}
