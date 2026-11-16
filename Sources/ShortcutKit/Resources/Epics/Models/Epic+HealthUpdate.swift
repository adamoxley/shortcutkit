import Foundation

extension Epic.Health {
    /// One health update on an epic: its status, the text that came with it, and who made it.
    ///
    /// The V4 schema declares no required fields, so everything but `id` is optional, and `text` can be null. The
    /// field set is proposed and may change.
    public struct Update: Equatable, Sendable, Decodable {
        /// The update's identifier.
        public let id: Epic.Health.ID

        /// How the epic was doing.
        public let status: Status?

        /// The text that came with the update, or `nil` if there was none.
        public let text: String?

        /// The member who made the update.
        public let author: Member.Reference?

        /// When the update was made.
        public let createdAt: Date?

        /// When the update was last changed.
        public let updatedAt: Date?

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.Health.ID.self, forKey: .id)
            status = container.lenient(.status)
            text = container.lenient(.text)
            author = container.lenient(.author)
            createdAt = container.lenient(.createdAt)
            updatedAt = container.lenient(.updatedAt)
        }
    }
}
