import Foundation

extension Doc {
    /// The API's `DocSlim`: an identifier, a title, and the doc's address in the API.
    ///
    /// Other resources embed it, such as a recently viewed doc.
    ///
    /// The V4 spec requires every one of these on `DocSlim`, so they are read strictly. A slim doc that leaves one out
    /// fails to decode, and so does the item that holds it. The spec gives a slim doc no address on the web.
    @Entity(Doc.Field.self)
    public struct Slim: Hashable {
        /// The doc's identifier.
        public let id: Doc.ID

        /// The doc's title.
        public let title: String

        /// The address of the doc in the API.
        public let uri: URL

        public init(id: Doc.ID, title: String, uri: URL) {
            self.id = id
            self.title = title
            self.uri = uri
        }
    }
}
