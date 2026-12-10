import Foundation

extension WorkspaceToken {
    /// A workspace token in full.
    ///
    /// The API sends null for `last_used_at` when the token was never used and for `scopes` on a legacy token, so
    /// those are optional. A response that leaves any other field out fails to decode. The token's secret is never
    /// part of it.
    @Entity(WorkspaceToken.Field.self)
    public struct Full: Equatable {
        /// The token's identifier.
        public let id: WorkspaceToken.ID

        /// The description the token was given.
        public let description: String

        /// The scopes the token grants, such as `read`, `write` and `admin`, or `nil` for a legacy token.
        public let scopes: [String]?

        /// Whether the token has been disabled.
        public let disabled: Bool

        /// The email address of the member the token belongs to.
        public let emailAddress: String

        /// The member the token belongs to.
        public let member: Member.Slim

        /// When the token was last used, or `nil` when it never was.
        public let lastUsedAt: Date?

        /// When the token was made.
        public let createdAt: Date

        /// When the token was last changed.
        public let updatedAt: Date

        /// The address of the token in the API.
        public let uri: URL
    }
}
