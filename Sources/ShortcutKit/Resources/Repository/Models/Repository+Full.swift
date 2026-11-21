import Foundation

extension Repository {
    /// A repository with every field the API describes. The V4 spec marks none of them nullable.
    ///
    /// The embedded lists hold the first few items only: read a list's total for the count, or list them with
    /// ``Repositories/ByID/branches``, ``Repositories/ByID/commits`` and ``Repositories/ByID/pullRequests``.
    ///
    /// The request names every field in ``Repository/Field``.
    @Entity(Repository.Field.self)
    public struct Full: Equatable {
        /// The repository's identifier.
        public let id: Repository.ID

        /// The repository's name.
        public let name: String

        /// The repository's full name, such as `owner/repo-name`.
        public let fullName: String

        /// The address of the repository at the version control provider.
        public let externalURL: String

        /// When the repository was added.
        public let createdAt: Date

        /// When the repository was last changed.
        public let updatedAt: Date

        /// The address of the repository in the API.
        public let uri: URL

        /// The repository's branches.
        public let branches: EmbeddedList<Branch.Slim>

        /// The repository's commits.
        public let commits: EmbeddedList<Commit.Slim>

        /// The repository's pull requests.
        public let pullRequests: EmbeddedList<PullRequest.Slim>
    }
}
