import Foundation

/// A comment. Its models nest here, and `Comment.ID` identifies one.
public enum Comment {
    /// The identifier of a comment. The API's comment ids are 64-bit integers.
    public typealias ID = Identifier<Comment, Int>

    /// The API's `CommentSlim`: whether the comment was deleted, and its text, identifier and addresses.
    ///
    /// Other resources embed it, such as an epic's comments.
    ///
    /// The V4 spec requires every field of `CommentSlim` but allows null for `id`, `text`, `app_url` and `uri`, which
    /// is how a deleted comment arrives. Those four are optional, and `isDeleted` is not.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The comment's identifier, or `nil` when the comment was deleted.
        public let id: Comment.ID?

        /// The comment's text, or `nil` when the comment was deleted.
        public let text: String?

        /// Whether the comment has been deleted.
        public let isDeleted: Bool

        /// The address of the comment's page on the web, or `nil` when the comment was deleted.
        public let appURL: URL?

        /// The address of the comment in the API, or `nil` when the comment was deleted.
        public let uri: URL?

        public init(id: Comment.ID?, text: String?, isDeleted: Bool, appURL: URL?, uri: URL?) {
            self.id = id
            self.text = text
            self.isDeleted = isDeleted
            self.appURL = appURL
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, text, uri
            case isDeleted = "deleted"
            case appURL = "app_url"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decodeIfPresent(Comment.ID.self, forKey: .id)
            text = try container.decodeIfPresent(String.self, forKey: .text)
            isDeleted = try container.decode(Bool.self, forKey: .isDeleted)
            appURL = try container.decodeIfPresent(URL.self, forKey: .appURL)
            uri = try container.decodeIfPresent(URL.self, forKey: .uri)
        }
    }
}
