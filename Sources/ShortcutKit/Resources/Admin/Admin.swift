import Foundation

extension ShortcutClient {
    /// Operations that need a token with the `admin` scope.
    public var admin: Admin {
        Admin(client: self)
    }
}

/// The workspace's admin operations, reached through ``ShortcutClient/admin``.
public struct Admin: Sendable {
    let client: ShortcutClient

    /// The workspace's API tokens.
    public var tokens: Tokens {
        Tokens(client: client)
    }
}
