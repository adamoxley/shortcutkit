import Foundation

/// A token and a workspace, built together and never changed.
///
/// A new sign-in is a new identity, and a new identity needs a new ``ShortcutClient``. The SDK holds the token only
/// in memory. It never stores it, clears it or signs anyone out.
///
/// The token is an API token, or the OAuth access token an agent receives when it is activated in a workspace. Both are
/// sent the same way. An access token expires after 30 minutes, so an agent builds a new identity and a new client each
/// time it refreshes its token. The SDK does not run the OAuth flow.
public struct Identity: Sendable, CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    /// A non-secret identifier for one identity: its workspace and a session id.
    ///
    /// It is safe to put in errors and logs. The session id is generated once when the identity is created, is kept
    /// by copies of it, and is never derived from the token, so two identities for the same token and workspace
    /// still have different identifiers.
    public struct ID: Hashable, Sendable, CustomStringConvertible {
        /// The workspace slug.
        public let workspace: String

        /// The id generated when the identity was created.
        public let session: UUID

        public var description: String {
            "\(workspace)/\(session.uuidString)"
        }
    }

    /// The workspace slug, for example `acme`.
    public let workspace: String

    /// The non-secret identifier of this identity.
    public let id: ID

    let token: String

    /// The workspace and identifier. The token is never part of any description.
    public var description: String {
        "Identity(workspace: \(workspace), id: \(id))"
    }

    public var debugDescription: String {
        description
    }

    /// What `dump` and other reflection shows: the workspace and identifier, and never the token.
    public var customMirror: Mirror {
        Mirror(self, children: ["workspace": workspace, "id": id], displayStyle: .struct)
    }

    /// - Parameters:
    ///   - token: A Shortcut API token, or an agent's OAuth access token.
    ///   - workspace: The slug of the workspace the token is used with.
    public init(token: String, workspace: String) {
        self.token = token
        self.workspace = workspace
        id = ID(workspace: workspace, session: UUID())
    }
}
