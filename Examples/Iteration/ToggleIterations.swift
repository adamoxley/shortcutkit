import Foundation
import ShortcutKit

/// Turns the Iterations feature on or off for the workspace. Both need a token whose member may change the workspace's
/// features, or they throw `.forbidden`. Story templates are switched the same way with `client.entityTemplates`.
func setIterations(enabled: Bool, with client: ShortcutClient) async throws {
    if enabled {
        try await client.iterations.enable()
    } else {
        try await client.iterations.disable()
    }
}
