import Foundation

extension Epic {
    /// The workspace's epic workflow. It belongs to the workspace, not to any one epic. `Epic.Workflow.ID` identifies it.
    public enum Workflow {
        /// The identifier of the epic workflow. The API's workflow ids are 64-bit integers.
        public typealias ID = Identifier<Workflow, Int>

        /// The epic workflow with its default state and its states.
        ///
        /// The V4 schema declares no required fields, so everything but `id` is optional. The field set is proposed and
        /// may change.
        public struct Entity: Equatable, Sendable, Decodable {
            /// The workflow's identifier.
            public let id: Epic.Workflow.ID

            /// The state a new epic starts in.
            public let defaultState: Epic.State.Reference?

            /// The workflow's states.
            public let states: EmbeddedList<Epic.State.Entity>?

            /// When the workflow was created.
            public let createdAt: Date?

            /// When the workflow last changed.
            public let updatedAt: Date?

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: Field.self)

                id = try container.decode(Epic.Workflow.ID.self, forKey: .id)
                defaultState = container.lenient(.defaultState)
                states = container.lenient(.states)
                createdAt = container.lenient(.createdAt)
                updatedAt = container.lenient(.updatedAt)
            }
        }
    }
}
