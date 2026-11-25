import Foundation

extension EpicComment {
    /// A comment on an epic with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The request names every field in ``EpicComment/Field``.
    ///
    /// ``id`` is always present. The API sends a deleted comment with a null `id`, so for one the identifier is read
    /// from the comment's own addresses, which still name it. That path format is not in the spec, so a response
    /// whose addresses hold no identifier fails to decode. ``parentID`` is recovered the same way for a reply to a
    /// deleted comment, whose `parent_comment` carries no identifier either.
    public struct Full: FieldsModel, Equatable {
        /// The comment's identifier. For a deleted comment it is read from the comment's addresses.
        public let id: Comment.ID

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

        /// The identifier of the comment this one replies to, or `nil` for a top-level comment. It is present when
        /// the parent was deleted too.
        public let parentID: Comment.ID?

        /// The comment this one replies to, or `nil` for a top-level comment. When the parent was deleted its
        /// identifier, text and addresses are `nil`; use ``parentID``.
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

        public static var fields: Fields<EpicComment.Field> { Stored.fields }

        public init(from decoder: any Decoder) throws {
            let stored = try Stored(from: decoder)
            let addresses = [
                stored.uri, stored.comments.listURL, stored.mentionedMembers.listURL,
                stored.mentionedTeams.listURL,
            ].compactMap { $0 }
            let chains = addresses.map(Self.commentIDs(in:))

            guard let id = stored.id ?? chains.compactMap(\.last).first else {
                throw DecodingError.dataCorrupted(
                    .init(
                        codingPath: decoder.codingPath,
                        debugDescription: "A deleted comment's addresses hold no comment identifier."
                    )
                )
            }

            self.id = id
            text = stored.text
            deleted = stored.deleted
            author = stored.author
            createdAt = stored.createdAt
            updatedAt = stored.updatedAt
            parentComment = stored.parentComment
            parentID = stored.parentComment.flatMap { parent in
                parent.id ?? chains.first { $0.count >= 2 }.map { $0[$0.count - 2] }
            }
            comments = stored.comments
            epic = stored.epic
            appURL = stored.appURL
            uri = stored.uri
            externalID = stored.externalID
            mentionedMembers = stored.mentionedMembers
            mentionedTeams = stored.mentionedTeams
        }

        /// The comment identifiers in a path, outermost first: the number after each `comments` or
        /// `threaded-comments` segment.
        private static func commentIDs(in url: URL) -> [Comment.ID] {
            let segments = url.pathComponents
            return segments.indices.dropLast().compactMap { index in
                guard segments[index] == "comments" || segments[index] == "threaded-comments" else { return nil }
                return Int(segments[index + 1]).map { Comment.ID($0) }
            }
        }

        /// The fields as the API sends them, before an identifier is recovered.
        @Entity(EpicComment.Field.self)
        fileprivate struct Stored {
            let id: Comment.ID?
            let text: String?
            let deleted: Bool
            let author: Member.Slim
            let createdAt: Date
            let updatedAt: Date
            let parentComment: Comment.Slim?
            let comments: EmbeddedList<Comment.Slim>
            let epic: Epic.Slim
            let appURL: URL?
            let uri: URL?
            let externalID: String?
            let mentionedMembers: EmbeddedList<Member.Slim>
            let mentionedTeams: EmbeddedList<Team.Slim>
        }
    }
}
