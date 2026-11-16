import Foundation
import ShortcutKit

/// A client for the workspace `acme` that sends its requests to `transport`.
func testClient(_ transport: some HTTPTransport, workspace: String = "acme") -> ShortcutClient {
    ShortcutClient(
        identity: Identity(token: "test-token", workspace: workspace),
        configuration: Configuration(transport: transport)
    )
}
