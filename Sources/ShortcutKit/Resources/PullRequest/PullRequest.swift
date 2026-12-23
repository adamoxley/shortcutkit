import Foundation

/// A pull request in a connected repository, which Shortcut links to the stories it was opened for.
public enum PullRequest {
    /// The identifier of a pull request. The API's pull request ids are 64-bit integers.
    public typealias ID = Identifier<PullRequest, Int>

    /// A short form of a pull request, which other resources embed, such as a story's pull requests.
    ///
    /// Every property is required, so a slim pull request that leaves one out fails to decode, and so does the item
    /// that holds it.
    @Entity(PullRequest.Field.self)
    public struct Slim: Hashable {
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
    }
}
