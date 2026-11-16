import Foundation

extension Epic.State {
    /// How a list of epic states is ordered. The API orders by position in the workflow.
    public enum Order: Sendable, Hashable {
        /// By `position`, in the given direction.
        case position(SortDirection)
    }

    /// One state of the epic workflow, with what describes it.
    ///
    /// The V4 schema declares no required fields, so everything but `id` is optional, and `color` can be null. Its
    /// ``kind`` is unknown-safe. The field set is proposed and may change.
    public struct Summary: Projection, Equatable {
        /// The state's identifier.
        public let id: Epic.State.ID

        /// The state's name, such as "In Progress".
        public let name: String?

        /// The state's description.
        public let description: String?

        /// The state's colour as the API gives it, or `nil` if it has none.
        public let color: String?

        /// Where the state sits in the workflow.
        public let position: Int?

        /// What kind of state it is.
        public let kind: Kind?

        /// When the state was created.
        public let createdAt: Date?

        /// When the state last changed.
        public let updatedAt: Date?

        public static let fields = ["id", "name", "description", "color", "position", "type", "created_at", "updated_at"]

        private enum CodingKeys: String, CodingKey {
            case id, name, description, color, position
            case kind = "type"
            case createdAt = "created_at"
            case updatedAt = "updated_at"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Epic.State.ID.self, forKey: .id)
            name = container.lenient(.name)
            description = container.lenient(.description)
            color = container.lenient(.color)
            position = container.lenient(.position)
            kind = container.lenient(.kind)
            createdAt = container.lenient(.createdAt)
            updatedAt = container.lenient(.updatedAt)
        }
    }
}

extension Epic {
    /// The workspace's epic workflow. It belongs to the workspace, not to any one epic. `Epic.Workflow.ID` identifies it.
    public enum Workflow {
        /// The identifier of the epic workflow. The API's workflow ids are 64-bit integers.
        public typealias ID = Identifier<Workflow, Int>

        /// The epic workflow with its default state and its states.
        ///
        /// The V4 schema declares no required fields, so everything but `id` is optional. The field set is proposed and
        /// may change.
        public struct Summary: Projection, Equatable {
            /// The workflow's identifier.
            public let id: Epic.Workflow.ID

            /// The state a new epic starts in.
            public let defaultState: Epic.State.Reference?

            /// The workflow's states.
            public let states: EmbeddedList<Epic.State.Summary>?

            /// When the workflow was created.
            public let createdAt: Date?

            /// When the workflow last changed.
            public let updatedAt: Date?

            public static let fields = ["id", "default_epic_state", "epic_states", "created_at", "updated_at"]

            private enum CodingKeys: String, CodingKey {
                case id
                case defaultState = "default_epic_state"
                case states = "epic_states"
                case createdAt = "created_at"
                case updatedAt = "updated_at"
            }

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                id = try container.decode(Epic.Workflow.ID.self, forKey: .id)
                defaultState = container.lenient(.defaultState)
                states = container.lenient(.states)
                createdAt = container.lenient(.createdAt)
                updatedAt = container.lenient(.updatedAt)
            }
        }
    }
}
