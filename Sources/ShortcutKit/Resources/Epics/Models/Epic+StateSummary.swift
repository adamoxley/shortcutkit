import Foundation

extension Epic.State {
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

        public static let fields = [
            "id", "name", "description", "color", "position", "type", "created_at", "updated_at",
        ]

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
