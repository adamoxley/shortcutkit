import Foundation

/// What story comments and epic comments share: `Comment.ID`, and the slim form that other resources embed.
///
/// A comment's full form differs by where it lives, so it is ``StoryComment/Full`` or ``EpicComment/Full``.
public enum Comment {
    /// The identifier of a story comment or an epic comment. The API's comment ids are 64-bit integers.
    public typealias ID = Identifier<Comment, Int>

    /// The API's `CommentSlim` and `ThreadedCommentSlim`, which have the same fields: whether the comment was deleted,
    /// and its text, identifier and addresses.
    ///
    /// Other resources embed it: a story's or epic's comments, a comment's parent and an epic comment's replies.
    ///
    /// The V4 spec requires every field but allows null for `id`, `text`, `app_url` and `uri`, which is how a deleted
    /// comment arrives. Those four are optional, and `deleted` is not.
    @Entity(Comment.Field.self)
    public struct Slim: Hashable {
        /// The comment's identifier, or `nil` when the comment was deleted.
        public let id: Comment.ID?

        /// The comment's text, or `nil` when the comment was deleted.
        public let text: String?

        /// Whether the comment has been deleted.
        public let deleted: Bool

        /// The address of the comment's page on the web, or `nil` when the comment was deleted.
        public let appURL: URL?

        /// The address of the comment in the API, or `nil` when the comment was deleted.
        public let uri: URL?

        public init(id: Comment.ID?, text: String?, deleted: Bool, appURL: URL?, uri: URL?) {
            self.id = id
            self.text = text
            self.deleted = deleted
            self.appURL = appURL
            self.uri = uri
        }
    }

    /// The fields of the slim form.
    public enum Field: FieldNamespace {
        public static let id = FieldDescriptor<Field, Comment.ID?>("id")
        public static let text = FieldDescriptor<Field, String?>("text")
        public static let deleted = FieldDescriptor<Field, Bool>("deleted")
        public static let appURL = FieldDescriptor<Field, URL?>("app_url")
        public static let uri = FieldDescriptor<Field, URL?>("uri")
    }
}
