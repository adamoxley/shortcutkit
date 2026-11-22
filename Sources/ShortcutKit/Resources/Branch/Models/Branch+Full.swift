import Foundation

extension Branch {
    /// A branch with every field the API describes. The V4 spec marks none of them nullable.
    ///
    /// The embedded lists hold the first few items only: read a list's total for the count, or list them with
    /// ``Branches/ByID/pullRequests`` and ``Branches/ByID/stories``.
    ///
    /// The request names every field in ``Branch/Field``.
    @Entity(Branch.Field.self)
    public struct Full: Equatable {
        /// The branch's identifier.
        public let id: Branch.ID

        /// The branch's name.
        public let name: String

        /// Whether the branch has been deleted.
        public let deleted: Bool

        /// The address of the branch at the version control provider.
        public let externalURL: String

        /// The repository that holds the branch.
        public let repository: Repository.Slim

        /// When the branch was added.
        public let createdAt: Date

        /// When the branch was last changed.
        public let updatedAt: Date

        /// The address of the branch in the API.
        public let uri: URL

        /// The pull requests from the branch.
        public let pullRequests: EmbeddedList<PullRequest.Slim>

        /// The stories the branch is attached to.
        public let stories: EmbeddedList<Story.Slim>
    }
}
