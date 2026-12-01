import Foundation

extension Doc {
    /// A doc in full.
    ///
    /// The API can send null for `content_html` and `content_markdown`, and says they are only present when a get asks
    /// for a content format. It also sends null for the `title` of an untitled doc. These are the only optional
    /// properties. Pass `content:` to a get to have one filled. A
    /// response that leaves any other field out fails to decode. The embedded lists hold the first few items only: read a
    /// list's total for the count, or list them with ``Docs/ByID/collections`` and ``Docs/ByID/followers``.
    @Entity(Doc.Field.self)
    public struct Full: Equatable {
        /// The doc's identifier.
        public let id: Doc.ID

        /// The doc's title, or `nil` for a doc that has none. The spec says the title is always a string, but the API sends
        /// null for an untitled doc.
        public let title: String?

        /// Whether the doc is archived.
        public let archived: Bool

        /// The member who made the doc.
        public let creator: Member.Slim

        /// The doc's content as HTML, or `nil` unless a get asked for it in that format.
        public let contentHTML: String?

        /// The doc's content as Markdown, or `nil` unless a get asked for it in that format.
        public let contentMarkdown: String?

        /// When the doc was made.
        public let createdAt: Date

        /// When the doc was last changed.
        public let updatedAt: Date

        /// The address of the doc in the API.
        public let uri: URL

        /// The collections the doc belongs to.
        public let collections: EmbeddedList<Collection.Slim>

        /// The members who follow the doc.
        public let followers: EmbeddedList<Member.Slim>
    }
}
