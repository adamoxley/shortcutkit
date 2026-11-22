import Foundation

extension StoryComment {
    /// A comment to post on a story, or a reply to a comment on it. The API needs the text; everything else is
    /// optional, and a field left `nil` is left out of the request.
    ///
    /// ```swift
    /// let comment = try await client.stories(id).comments.create(.init(text: "Looks good."))
    /// let reply = try await client.stories(id).comments.create(.init(text: "Agreed.", parentCommentID: comment.id))
    /// ```
    ///
    /// The API allows one level of replies. A reply to a reply throws ``ShortcutError/validation(fields:response:)``
    /// from the API's `422`.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The comment's text, up to 100,000 characters.
        public var text: String

        /// The member the comment is written as. The token's member applies when `nil`.
        public var authorID: Member.ID?

        /// The id the comment has in another system, up to 128 characters.
        public var externalID: String?

        /// The comment this replies to, or `nil` for a top-level comment.
        public var parentCommentID: Comment.ID?

        /// The fields whose value breaks a limit the spec states, so the comment is rejected before it is sent.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if text.unicodeScalars.count > 100_000 {
                fields.append(.init(name: "text", reason: "must be at most 100,000 characters"))
            }

            if let externalID, externalID.unicodeScalars.count > 128 {
                fields.append(.init(name: "external_id", reason: "must be at most 128 characters"))
            }

            return fields
        }
    }
}
