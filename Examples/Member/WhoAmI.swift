import Foundation
import ShortcutKit

/// Asks the API who the client's token belongs to. Every call is a request: nothing is cached, so the answer is never
/// stale. The client does not compare the workspace slug it returns with the one the client was built with, so check
/// that yourself if it matters to you.
func whoAmI(with client: ShortcutClient) async throws {
    do {
        let whoami = try await client.whoami()

        if let member = whoami.member {
            print("member:    \(member.name) (@\(member.mentionName))")
        }

        if let workspace = whoami.workspace {
            print("workspace: \(workspace.name) [\(workspace.slug)]")
        }

        if let scopes = whoami.scopes {
            print("scopes:    \(scopes.joined(separator: ", "))")
        }

        if let workflow = whoami.defaultWorkflow {
            print("workflow:  \(workflow.name)")
        }

        if let state = whoami.defaultWorkflowState {
            print("state:     \(state.name)")
        }
    } catch ShortcutError.unauthorized {
        print("The token was rejected.")
    } catch ShortcutError.forbidden {
        print("The token is valid but not permitted.")
    }
}
