import Foundation
import ShortcutKit
import ShortcutKitTesting

// `ShortcutKitTesting` is its own library product, so only your test targets need it. `MockTransport` answers each
// request from a script, and records what the code under test sent. It ships no fixtures: the replies are yours.

/// A client whose requests are answered from a script instead of the network, and the transport that holds it.
func makeScriptedClient() -> (client: ShortcutClient, transport: MockTransport) {
    let transport = MockTransport()

    transport.script(
        .init(method: "GET", path: "/api/v4/acme/members/me"),
        reply: .json(#"{"id":"00000000-0000-4000-8000-000000000001","name":"Ada"}"#)
    )

    // A failure the API answers with, so the code under test can be checked against it.
    transport.script(
        .init(method: "GET", path: "/api/v4/acme/epics/404"),
        reply: .json(#"{"message":"Epic not found"}"#, status: 404)
    )

    // `times` limits how many requests an entry answers, so the first call and a retry can get different answers.
    transport.script(.init(method: "DELETE"), reply: .empty(), times: 1)

    let client = ShortcutClient(
        identity: Identity(token: "test-token", workspace: "acme"),
        configuration: Configuration(transport: transport)
    )

    return (client, transport)
}

/// Reads back what the code under test sent: a `URLRequest` for each request, in order.
func describeRequests(sentTo transport: MockTransport) -> [String] {
    transport.requests.map { request in
        guard let method = request.httpMethod, let url = request.url else {
            return "a request with no method or address"
        }

        return "\(method) \(url.path)"
    }
}

/// A request nothing in the script matches throws `MockTransport.UnscriptedRequest`, which the SDK reports as a
/// `ShortcutError.transport`. Pass `onUnscriptedRequest` to fail a test at that point, even when the code under test
/// catches the error.
func makeStrictTransport(onUnscripted fail: @escaping @Sendable (String) -> Void) -> MockTransport {
    MockTransport(onUnscriptedRequest: fail)
}
