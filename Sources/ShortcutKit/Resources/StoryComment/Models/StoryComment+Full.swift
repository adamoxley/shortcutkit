import Foundation

extension StoryComment {
    /// A comment on a story with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `id`, `text`, `app_url`, `uri`, `external_id` and `parent_comment` nullable, which is how a
    /// deleted comment and a top-level comment arrive, so they are the only optional properties. A response that leaves
    /// any other field out fails to decode.
    ///
    /// The request names every field in ``StoryComment/Field``.
    @Entity(StoryComment.Field.self)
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

        /// Where the comment sits in the story's thread.
        public let position: Int

        /// The reactions to the comment.
        public let reactions: EmbeddedList<Reaction.Slim>

        /// The story the comment is on.
        public let story: Story.Slim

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
