import Foundation

extension PullRequest {
    /// A pull request's own fields, without its embedded list. It is what the pull request routes return by default.
    ///
    /// This is not ``Slim``, the form other resources embed: the spec's `PullRequestSlim` has a `name`, but a
    /// `PullRequest` has a `title` and no `name`, so a request for `Slim` fields could not be answered. The V4 spec
    /// marks none of these fields nullable.
    @Entity(PullRequest.Field.self)
    public struct Summary: Hashable {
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

        /// When the pull request was added.
        public let createdAt: Date

        /// When the pull request was last changed.
        public let updatedAt: Date

        /// The address of the pull request in the API.
        public let uri: URL
    }
}
