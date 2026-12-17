import Foundation

extension Commit {
    /// A commit in full.
    ///
    /// The API can send null for `updated_at`, and the `author` is not always a member of the workspace. A commit from
    /// a repository that has been removed is kept, with the links that are no longer available left out, so
    /// `repository` and `externalURL` are optional as well. They are the only optional properties. The embedded list holds the first few stories only: read its total for the count, or
    /// list them with ``Commits/ByID/stories``.
    @Entity(Commit.Field.self)
    public struct Full: Equatable {
        /// The commit's identifier.
        public let id: Commit.ID

        /// The commit message, truncated to its first line.
        public let message: String

        /// The commit's hash.
        public let hash: String

        /// The member who made the commit, or `nil` when the author is not a member.
        public let author: Member.Slim?

        /// The address of the commit at the version control provider, or `nil` when it is no longer available.
        public let externalURL: String?

        /// The repository that holds the commit, or `nil` when the repository has been removed.
        public let repository: Repository.Slim?

        /// When the commit was pushed.
        public let timestamp: Date

        /// When the commit was added.
        public let createdAt: Date

        /// When the commit was last changed, or `nil` when it has not been.
        public let updatedAt: Date?

        /// The address of the commit in the API.
        public let uri: URL

        /// The stories the commit is attached to.
        public let stories: EmbeddedList<Story.Slim>
    }
}
