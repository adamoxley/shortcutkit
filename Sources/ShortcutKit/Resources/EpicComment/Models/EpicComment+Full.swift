import Foundation

extension EpicComment {
    /// A comment on an epic with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The request names every field in ``EpicComment/Field``.
    @Entity(EpicComment.Field.self)
    public struct Full: Equatable {
        /// The comment's identifier, or `nil` when the comment was deleted.
        public let id: Comment.ID?

        /// The comment's text, or `nil` when the comment was deleted.
        public let text: String?

        /// Whether the comment has been deleted.
        public let deleted: Bool

        /// The member who wrote the comment.
        public let author: Member.Slim

        /// When the comment was made.
        public let createdAt: Date

        /// When the comment was last changed.
        public let updatedAt: Date

        /// The comment this one replies to, or `nil` for a top-level comment.
        public let parentComment: Comment.Slim?

        /// The replies to this comment.
        public let comments: EmbeddedList<Comment.Slim>

        /// The epic the comment is on.
        public let epic: Epic.Slim

        /// The address of the comment's page on the web, or `nil` when the comment was deleted.
        public let appURL: URL?

        /// The address of the comment in the API, or `nil` when the comment was deleted.
        public let uri: URL?

        /// The id the comment has in another system, or `nil` when it has none.
        public let externalID: String?

        /// The members the comment mentions.
        public let mentionedMembers: EmbeddedList<Member.Slim>

        /// The teams the comment mentions.
        public let mentionedTeams: EmbeddedList<Team.Slim>
    }
}
