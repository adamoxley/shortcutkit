import Foundation

extension KeyResult {
    /// A short form of a key result, which other resources embed, such as an objective's key results.
    ///
    /// Every property is required, so a slim key result that leaves one out fails to decode, and so does the item that
    /// holds it.
    @Entity(KeyResult.Field.self)
    public struct Slim: Hashable {
        /// The key result's identifier.
        public let id: KeyResult.ID

        /// The key result's name.
        public let name: String

        /// The address of the key result in the API.
        public let uri: URL

        public init(id: KeyResult.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
