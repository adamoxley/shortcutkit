import Foundation

/// A pull request. Its models nest here, and `PullRequest.ID` identifies one.
public enum PullRequest {
    /// The identifier of a pull request. The API's pull request ids are 64-bit integers.
    public typealias ID = Identifier<PullRequest, Int>

    /// The API's `PullRequestSlim`.
    ///
    /// Other resources embed it, such as a story's pull requests.
    ///
    /// The V4 spec requires every one of these on `PullRequestSlim`, so they are read strictly. A slim pull request that
    /// leaves one out fails to decode, and so does the item that holds it.
    public struct Slim: Decodable, Sendable, Hashable {
        /// The pull request's identifier.
        public let id: PullRequest.ID

        /// The pull request's name.
        public let name: String

        /// The address of the pull request in the API.
        public let uri: URL

        public init(id: PullRequest.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }

        private enum CodingKeys: String, CodingKey {
            case id, name, uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(PullRequest.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
