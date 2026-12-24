import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CreateAgentSessionTests {
    private let path = "/api/v4/acme/agent-sessions"
    private let key = AgentSession.IdempotencyKey()

    /// Spec: `POST /api/v4/{workspace-slug}/agent-sessions` takes `entity_type` (`story` or `epic`), `entity_id` and
    /// `idempotency_key`, which are all required, and answers `201` with the session.
    @Test func aSessionOnAStoryIsCreatedWithItsKeyAndTheSessionIsRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/get", in: .module, status: 201))

        let session = try await testClient(transport).agentSessions.create(on: .story(Story.ID(123)), idempotencyKey: key)

        expectRequest(
            transport.requests.first, method: "POST", path: path, query: [:],
            json: #"{"entity_type":"story","entity_id":123,"idempotency_key":"\#(key)"}"#)
        #expect(session.target == .story(Story.ID(123)))
        #expect(session.status == .active)
    }

    @Test func aSessionOnAnEpicNamesTheEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/get.closed", in: .module, status: 201))

        _ = try await testClient(transport).agentSessions.create(on: .epic(Epic.ID(31)), idempotencyKey: key)

        expectRequest(
            transport.requests.first,
            json: #"{"entity_type":"epic","entity_id":31,"idempotency_key":"\#(key)"}"#)
    }

    @Test(arguments: [
        (403, "An agent installation token is required."),
        (404, "Session entity not found."),
        (422, "Enable session events before creating a session."),
        (409, "Idempotency key already used with different session content."),
    ])
    func eachRefusalIsItsOwnError(status: Int, message: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"\#(message)"}"#, status: status))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).agentSessions.create(on: .story(Story.ID(1)), idempotencyKey: key)
        }

        let expected = ShortcutError.Response(method: "POST", path: path, status: status, message: message)
        switch (status, error) {
        case (403, .forbidden(expected)?), (404, .notFound(expected)?), (409, .conflict(expected)?),
            (422, .validation(nil, expected)?):
            break
        default:
            Issue.record("Unexpected error for \(status): \(String(describing: error))")
        }
    }
}
