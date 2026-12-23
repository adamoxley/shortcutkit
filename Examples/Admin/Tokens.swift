import Foundation
import ShortcutKit

/// Walks every API token of the workspace, disabled ones included. It needs a token with the `admin` scope, and
/// throws `.forbidden` without it. A token's secret is never part of what comes back.
func listTokens(with client: ShortcutClient) async throws {
    for try await token in client.admin.tokens.all(disabled: .include) {
        print(token.description)

        if let scopes = token.scopes {
            print("  scopes: \(scopes)")
        }

        if let lastUsedAt = token.lastUsedAt {
            print("  last used \(lastUsedAt.formatted())")
        }
    }
}

/// Deletes one token, which stops working at once. Deleting the token the client is using locks the client out.
func deleteToken(_ id: WorkspaceToken.ID, with client: ShortcutClient) async throws {
    try await client.admin.tokens(id).delete()
}
