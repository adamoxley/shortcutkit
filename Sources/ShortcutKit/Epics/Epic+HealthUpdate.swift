import Foundation

extension Epic.Health {
    /// How a list of an epic's health updates is ordered.
    public enum Order: Sendable, Hashable {
        /// By when each update was last changed, in the given direction.
        case updatedAt(SortDirection)

        /// By when each update was made, in the given direction.
        case createdAt(SortDirection)
    }

    /// One health update on an epic: its status, the text that came with it, and who made it.
    ///
    /// The V4 schema declares no required fields, so everything but `id` is optional, and `text` can be null. The
    /// field set is proposed and may change.
    public struct Update: Projection, Equatable {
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

        public static let fields = ["id", "status", "text", "author", "created_at", "updated_at"]

        private enum CodingKeys: String, CodingKey {
            case id, status, text, author
            case createdAt = "created_at"
            case updatedAt = "updated_at"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Epic.Health.ID.self, forKey: .id)
            status = container.lenient(.status)
            text = container.lenient(.text)
            author = container.lenient(.author)
            createdAt = container.lenient(.createdAt)
            updatedAt = container.lenient(.updatedAt)
        }
    }
}
