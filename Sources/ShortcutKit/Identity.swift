import Foundation

/// A token and a workspace, built together and never changed.
///
/// A new sign-in is a new identity, and a new identity needs a new ``ShortcutClient``. The SDK holds the token only
/// in memory. It never stores it, clears it or signs anyone out.
public struct Identity: Sendable {
    /// A non-secret identifier for one identity: its workspace and a session id.
    ///
    /// It is safe to put in errors and logs. The session id is generated once when the identity is created, is kept
    /// by copies of it, and is never derived from the token, so two identities for the same token and workspace
    /// still have different identifiers.
    public struct ID: Hashable, Sendable {
        /// The workspace slug.
        public let workspace: String

        /// The id generated when the identity was created.
        public let session: UUID
    }

    /// The workspace slug, for example `acme`.
    public let workspace: String

    /// The non-secret identifier of this identity.
    public let id: ID

    let token: String

    /// - Parameters:
    ///   - token: A Shortcut API token.
    ///   - workspace: The slug of the workspace the token is used with.
    public init(token: String, workspace: String) {
        self.token = token
        self.workspace = workspace
        id = ID(workspace: workspace, session: UUID())
    }
}
