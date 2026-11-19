import Foundation

extension KeyResult {
    /// The API's `KeyResultSlim`: an identifier, a name, and the key result's address in the API.
    ///
    /// Other resources embed it, such as an objective's key results.
    ///
    /// The V4 spec requires every one of these on `KeyResultSlim`, so they are read strictly. A slim key result that
    /// leaves one out fails to decode, and so does the item that holds it.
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
