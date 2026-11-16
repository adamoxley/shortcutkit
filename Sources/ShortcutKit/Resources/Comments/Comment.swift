/// A comment. Its projections nest here, and `Comment.ID` identifies one.
public enum Comment {
    /// The identifier of a comment. The API's comment ids are 64-bit integers.
    public typealias ID = Identifier<Comment, Int>

    /// The minimal comment that other resources embed, such as an epic's comments.
    ///
    /// The field set is proposed and may change.
    public struct Reference: Decodable, Sendable, Hashable {
        /// The comment's identifier.
        public let id: Comment.ID

        /// The comment's text.
        public let text: String?

        /// Whether the comment has been deleted.
        public let isDeleted: Bool?

        private enum CodingKeys: String, CodingKey {
            case id, text
            case isDeleted = "deleted"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Comment.ID.self, forKey: .id)
            text = container.lenient(.text)
            isDeleted = container.lenient(.isDeleted)
        }
    }
}
