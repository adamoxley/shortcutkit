import Foundation
import ShortcutKit

/// Turns the Iterations feature on or off for the workspace. Either throws `.forbidden` when the API refuses the
/// token. Story templates are switched the same way with `client.entityTemplates`.
func setIterations(enabled: Bool, with client: ShortcutClient) async throws {
    if enabled {
        try await client.iterations.enable()
    } else {
        try await client.iterations.disable()
    }
}
