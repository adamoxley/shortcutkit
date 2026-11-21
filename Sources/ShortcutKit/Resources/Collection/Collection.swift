import Foundation

/// A collection of docs. Its models nest here, and `Collection.ID` identifies one.
///
/// The name is the spec's, so in a file that imports ShortcutKit, `Collection` means this type and the standard
/// library's protocol is `Swift.Collection`.
public enum Collection {
    /// The identifier of a collection. The API's collection ids are UUIDs.
    public typealias ID = Identifier<Collection, UUID>

    /// The API's `CollectionSlim`: an identifier, a name and the collection's address in the API.
    ///
    /// Other resources embed it, such as a doc's collections.
    ///
    /// The V4 spec requires every one of these on `CollectionSlim`, so they are read strictly. A slim collection that
    /// leaves one out fails to decode, and so does the item that holds it.
    @Entity(Collection.Field.self)
    public struct Slim: Hashable {
        /// The collection's identifier.
        public let id: Collection.ID

        /// The collection's name.
        public let name: String

        /// The address of the collection in the API.
        public let uri: URL

        public init(id: Collection.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
