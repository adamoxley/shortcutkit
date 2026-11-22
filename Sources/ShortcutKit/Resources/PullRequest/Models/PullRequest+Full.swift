import Foundation

extension PullRequest {
    /// A pull request with every field the API describes. The V4 spec marks none of them nullable.
    ///
    /// The embedded list holds the first few stories only: read its total for the count, or list them with
    /// ``PullRequests/ByID/stories``.
    ///
    /// The request names every field in ``PullRequest/Field`` that a pull request has.
    @Entity(PullRequest.Field.self)
    public struct Full: Equatable {
        /// The pull request's identifier.
        public let id: PullRequest.ID

        /// The pull request's title.
        public let title: String

        /// Whether the pull request has been closed.
        public let closed: Bool

        /// Whether the pull request is a draft.
        public let draft: Bool

        /// The pull request's id at the version control provider.
        public let externalID: String

        /// The address of the pull request at the version control provider.
        public let externalURL: String

        /// The branch the pull request is from.
        public let branch: Branch.Slim

        /// The branch the pull request is into.
        public let targetBranch: Branch.Slim

        /// The repository that holds the pull request.
        public let repository: Repository.Slim

        /// When the pull request was added.
        public let createdAt: Date

        /// When the pull request was last changed.
        public let updatedAt: Date

        /// The address of the pull request in the API.
        public let uri: URL

        /// The stories the pull request is attached to.
        public let stories: EmbeddedList<Story.Slim>
    }
}
