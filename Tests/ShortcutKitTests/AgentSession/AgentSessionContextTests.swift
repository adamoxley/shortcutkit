import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct AgentSessionContextTests {
    private let path = "/api/v4/acme/agent-sessions/00000000-0000-4000-8000-000000000501/context"
    private let sessionID = AgentSession.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000501")!)

    /// Spec: `GET /api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/context` takes no query and answers
    /// `text` and `truncated`, which are required, and `entity_name` and `comment_text`, which are optional.
    @Test func theContextIsTheTextAndTheNameOfTheStoryOrEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/context", in: .module))

        let context = try await testClient(transport).agentSessions(sessionID).context()

        expectRequest(transport.requests.first, method: "GET", path: path, query: [:])
        #expect(context.text.hasPrefix("Story 123: Rebuild the billing page"))
        #expect(context.truncated == false)
        #expect(context.entityName == "Rebuild the billing page")
        #expect(context.commentText == nil)
    }

    @Test func theCommentThatStartedTheSessionAndATruncatedTextAreRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/context.from-a-comment", in: .module))

        let context = try await testClient(transport).agentSessions(sessionID).context()

        #expect(context.truncated)
        #expect(context.commentText == "@triage-bot can you split this Story into smaller ones?")
    }

    @Test func theNameAndTheCommentAreOptional() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/context.minimal", in: .module))

        let context = try await testClient(transport).agentSessions(sessionID).context()

        #expect(context.text == "Epic 31")
        #expect(context.entityName == nil)
        #expect(context.commentText == nil)
    }

    @Test func aResponseWithoutTheTextFailsToDecode() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"truncated":false}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).agentSessions(sessionID).context()
        }
    }

    @Test func aMissingSessionIsNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Session not found."}"#, status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: path, status: 404, message: "Session not found."))
        ) {
            _ = try await testClient(transport).agentSessions(sessionID).context()
        }
    }
}
