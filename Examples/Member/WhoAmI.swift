import Foundation
import ShortcutKit

/// Asks the API who the client's token belongs to. Every call is a request: nothing is cached, so the answer is never
/// stale. The client does not compare the workspace slug it returns with the one the client was built with, so check
/// that yourself if it matters to you.
func whoAmI(with client: ShortcutClient) async throws {
    do {
        let whoami = try await client.whoami()

        print("member:    \(whoami.member?.name ?? "unknown") (@\(whoami.member?.mentionName ?? "?"))")
        print("workspace: \(whoami.workspace?.name ?? "unknown") [\(whoami.workspace?.slug ?? "?")]")
        print("scopes:    \(whoami.scopes?.joined(separator: ", ") ?? "none")")
        print("workflow:  \(whoami.defaultWorkflow?.name ?? "none")")
        print("state:     \(whoami.defaultWorkflowState?.name ?? "none")")
    } catch ShortcutError.unauthorized {
        print("The token was rejected.")
    } catch ShortcutError.forbidden {
        print("The token is valid but not permitted.")
    }
}
