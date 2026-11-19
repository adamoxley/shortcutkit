import Foundation

/// A repository. Its models nest here, and `Repository.ID` identifies one.
public enum Repository {
    /// The identifier of a repository. The API's repository ids are 64-bit integers.
    public typealias ID = Identifier<Repository, Int>

    /// The API's `RepositorySlim`.
    ///
    /// Other resources embed it, such as a branch's repository.
    ///
    /// The V4 spec requires every one of these on `RepositorySlim`, so they are read strictly. A slim repository that
    /// leaves one out fails to decode, and so does the item that holds it.
    @Entity(Repository.Field.self)
    public struct Slim: Hashable {
        /// The repository's identifier.
        public let id: Repository.ID

        /// The repository's name.
        public let name: String

        /// The address of the repository in the API.
        public let uri: URL

        public init(id: Repository.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }
    }
}
