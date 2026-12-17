import Foundation

extension Branch {
    /// A branch in full.
    ///
    /// A branch of a repository that has been removed is kept, with the links that are no longer available left out, so
    /// `repository` and `externalURL` are optional. Every other property is not.
    ///
    /// The embedded lists hold the first few items only: read a list's total for the count, or list them with
    /// ``Branches/ByID/pullRequests`` and ``Branches/ByID/stories``.
    @Entity(Branch.Field.self)
    public struct Full: Equatable {
        /// The branch's identifier.
        public let id: Branch.ID

        /// The branch's name.
        public let name: String

        /// Whether the branch has been deleted.
        public let deleted: Bool

        /// The address of the branch at the version control provider, or `nil` when it is no longer available.
        public let externalURL: String?

        /// The repository that holds the branch, or `nil` when the repository has been removed.
        public let repository: Repository.Slim?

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
