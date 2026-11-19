import Foundation

/// A commit. Its models nest here, and `Commit.ID` identifies one.
public enum Commit {
    /// The identifier of a commit. The API's commit ids are 64-bit integers.
    public typealias ID = Identifier<Commit, Int>

    /// The API's `CommitSlim`.
    ///
    /// Other resources embed it, such as a story's commits.
    ///
    /// The V4 spec requires every one of these on `CommitSlim`, so they are read strictly. A slim commit that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The commit's identifier.
        public let id: Commit.ID

        /// The commit's message.
        public let message: String

        /// The address of the commit in the API.
        public let uri: URL

        public init(id: Commit.ID, message: String, uri: URL) {
            self.id = id
            self.message = message
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, message, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Commit.ID.self, forKey: .id)
            message = try container.decode(String.self, forKey: .message)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
