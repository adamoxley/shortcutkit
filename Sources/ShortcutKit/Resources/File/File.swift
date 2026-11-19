import Foundation

/// A file. Its models nest here, and `File.ID` identifies one.
public enum File {
    /// The identifier of a file. The API's file ids are 64-bit integers.
    public typealias ID = Identifier<File, Int>

    /// The API's `FileSlim`.
    ///
    /// Other resources embed it, such as a story's files.
    ///
    /// The V4 spec requires every one of these on `FileSlim`, so they are read strictly. A slim file that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The file's identifier.
        public let id: File.ID

        /// The file's name.
        public let name: String

        /// The address of the file in the API.
        public let uri: URL

        public init(id: File.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, name, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(File.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
