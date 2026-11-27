import Foundation

/// A collection of docs.
///
/// The name is the API's, so in a file that imports ShortcutKit, `Collection` means this type and the standard
/// library's protocol is `Swift.Collection`.
public enum Collection {
    /// The identifier of a collection. The API's collection ids are UUIDs.
    public typealias ID = Identifier<Collection, UUID>

    /// A short form of a collection, which other resources embed, such as a doc's collections.
    ///
    /// Every property is required, so a slim collection that leaves one out fails to decode, and so does the item that
    /// holds it.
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
