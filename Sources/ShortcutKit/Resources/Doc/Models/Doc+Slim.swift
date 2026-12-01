import Foundation

extension Doc {
    /// A short form of a doc, which other resources embed, such as a recently viewed doc.
    ///
    /// Every property is required except `title`, which the API sends as null for an untitled doc, so a slim doc that leaves one out fails to decode, and so does the item that holds it.
    /// It has no address on the web.
    @Entity(Doc.Field.self)
    public struct Slim: Hashable {
        /// The doc's identifier.
        public let id: Doc.ID

        /// The doc's title, or `nil` for a doc that has none. The spec says the title is always a string, but the API sends
        /// null for an untitled doc.
        public let title: String?

        /// The address of the doc in the API.
        public let uri: URL

        public init(id: Doc.ID, title: String?, uri: URL) {
            self.id = id
            self.title = title
            self.uri = uri
        }
    }
}
