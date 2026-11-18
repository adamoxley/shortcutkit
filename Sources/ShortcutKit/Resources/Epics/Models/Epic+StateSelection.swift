import Foundation

extension Epic.State {
    /// A workflow state with the fields the caller chose.
    ///
    /// Every property but `id` is optional, because the fields are picked at run time with ``Shape/fields(_:)`` and the
    /// compiler cannot know which were asked for. A property is `nil` when it was not asked for. A field that was asked
    /// for is read as the spec says it is: if the spec does not allow null, the field must be there and not null, or
    /// decoding throws ``ShortcutError/decoding(_:)``, as it does for ``Slim`` and ``Full``. `color`, which the spec
    /// allows to be null, is `nil` when it is missing or null. For properties that are not optional, define your own
    /// model.
    public struct Selection: Identifiable, Equatable, Sendable, Decodable {
        /// The state's identifier. It is always asked for.
        public let id: Epic.State.ID

        /// The state's name, such as "In Progress".
        public let name: String?

        /// The state's description.
        public let description: String?

        /// The state's colour as the API gives it.
        public let color: String?

        /// Where the state sits in the workflow.
        public let position: Int?

        /// What kind of state it is.
        public let kind: Kind?

        /// When the state was created.
        public let createdAt: Date?

        /// When the state last changed.
        public let updatedAt: Date?

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.State.ID.self, forKey: .id)
            name = try container.selected(.name)
            description = try container.selected(.description)
            color = try container.selected(.color, nullable: true)
            position = try container.selected(.position)
            kind = try container.selected(.kind)
            createdAt = try container.selected(.createdAt)
            updatedAt = try container.selected(.updatedAt)
        }
    }
}
