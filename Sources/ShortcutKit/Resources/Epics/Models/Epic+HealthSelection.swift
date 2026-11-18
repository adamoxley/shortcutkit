import Foundation

extension Epic.Health {
    /// A health update with the fields the caller chose.
    ///
    /// Every property but `id` is optional, because the fields are picked at run time with ``Shape/fields(_:)`` and the
    /// compiler cannot know which were asked for. A property is `nil` when it was not asked for. A field that was asked
    /// for is read as the spec says it is: if the spec does not allow null, the field must be there and not null, or
    /// decoding throws ``ShortcutError/decoding(_:)``, as it does for ``Slim`` and ``Full``. A field the spec allows to
    /// be null (`text`, `objective` and `epic`) is `nil` when it is missing or null. For properties that are not
    /// optional, define your own model.
    public struct Selection: Identifiable, Equatable, Sendable, Decodable {
        /// The update's identifier. It is always asked for.
        public let id: Epic.Health.ID

        /// How the epic was doing.
        public let status: Status?

        /// The text that came with the update.
        public let text: String?

        /// The member who made the update.
        public let author: Member.Slim?

        /// The objective the update is for.
        public let objective: Objective.Reference?

        /// The epic the update is for.
        public let epic: Epic.Slim?

        /// When the update was made.
        public let createdAt: Date?

        /// When the update was last changed.
        public let updatedAt: Date?

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.Health.ID.self, forKey: .id)
            status = try container.selected(.status)
            text = try container.selected(.text, nullable: true)
            author = try container.selected(.author)
            objective = try container.selected(.objective, nullable: true)
            epic = try container.selected(.epic, nullable: true)
            createdAt = try container.selected(.createdAt)
            updatedAt = try container.selected(.updatedAt)
        }
    }
}
