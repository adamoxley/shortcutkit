import Foundation

/// A linked file. Its models nest here, and `LinkedFile.ID` identifies one.
public enum LinkedFile {
    /// The identifier of a linked file. The API's linked file ids are 64-bit integers.
    public typealias ID = Identifier<LinkedFile, Int>

    /// The API's `LinkedFileSlim`.
    ///
    /// Other resources embed it, such as a story's linked files.
    ///
    /// The V4 spec requires every one of these on `LinkedFileSlim`, so they are read strictly. A slim linked file that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The linked file's identifier.
        public let id: LinkedFile.ID

        /// The linked file's name.
        public let name: String

        /// The address of the linked file in the API.
        public let uri: URL

        public init(id: LinkedFile.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, name, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(LinkedFile.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
