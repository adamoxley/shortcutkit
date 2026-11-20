import Foundation

extension EpicComment {
    /// A comment on an epic, with its author, text, timestamps and the comment it replies to.
    ///
    /// The V4 spec allows null for a comment's `id` and `text`, which is how a deleted comment arrives, and for
    /// `parent_comment`, which a top-level comment has. Those three are optional. Every other field is read strictly,
    /// so a response that leaves one out fails to decode.
    @Entity(EpicComment.Field.self)
    public struct Slim: Hashable {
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
    }
}
