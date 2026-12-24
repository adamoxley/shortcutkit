import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct PromptAgentSessionTests {
    private let path = "/api/v4/acme/agent-sessions/00000000-0000-4000-8000-000000000501/prompts"
    private let sessionID = AgentSession.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000501")!)
    private let question = AgentActivity.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000604")!)
    private let key = AgentSession.IdempotencyKey()

    private func session(_ transport: MockTransport) -> AgentSessions.ByID {
        testClient(transport).agentSessions(sessionID)
    }

    // MARK: - What is sent

    /// Spec: `POST /api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/prompts` takes `idempotency_key`, `turn`
    /// and `body`, which are required, `in_reply_to`, the id of the question being answered, and `signal`, which is
    /// `stop`. It answers `201` with the stored activity.
    @Test func aMessageSendsTheKeyTheTurnAndTheText() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/prompt.message", in: .module, status: 201))

        let sent = try await session(transport).prompt(
            try .message("Also add a Story for the CSV export."), turn: 2, idempotencyKey: key)

        expectRequest(
            transport.requests.first, method: "POST", path: path,
            json: #"{"idempotency_key":"\#(key)","turn":2,"body":"Also add a Story for the CSV export."}"#)
        #expect(sent.content == .prompt("Also add a Story for the CSV export."))
        #expect(sent.turn == 3)
        #expect(sent.sequence == 12)
    }

    @Test func anAnswerNamesTheQuestionItAnswers() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/prompt.message", in: .module, status: 201))

        _ = try await session(transport).prompt(
            try .answer("backlog", to: question), turn: 2, idempotencyKey: key)

        expectRequest(
            transport.requests.first,
            json: #"{"idempotency_key":"\#(key)","turn":2,"body":"backlog","in_reply_to":"00000000-0000-4000-8000-000000000604"}"#
        )
    }

    @Test func aStopCarriesTheStopSignalAndIsReadBackWithIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/prompt.stop", in: .module, status: 201))

        let sent = try await session(transport).prompt(
            try .stop("Stop please"), turn: 2, idempotencyKey: key)

        expectRequest(
            transport.requests.first,
            json: #"{"idempotency_key":"\#(key)","turn":2,"body":"Stop please","signal":"stop"}"#)
        #expect(sent.signal == .stop)
        #expect(sent.turn == 2)
    }

    // MARK: - Rejected before anything is sent

    @Test func anEmptyOrTooLongTextIsRejectedWhenThePromptIsMade() {
        #expect(throws: ShortcutError.self) { _ = try AgentSession.Prompt.message("") }
        #expect(throws: ShortcutError.self) { _ = try AgentSession.Prompt.stop("") }
        #expect(throws: ShortcutError.self) { _ = try AgentSession.Prompt.answer("", to: question) }
        #expect(throws: ShortcutError.self) { _ = try AgentSession.Prompt.message(String(repeating: "a", count: 32_769)) }
        #expect(throws: Never.self) { _ = try AgentSession.Prompt.message(String(repeating: "a", count: 32_768)) }
    }

    @Test func aTurnBelowOneIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await session(transport).prompt(
                try .message("hi"), turn: 0, idempotencyKey: key)
        }
        #expect(transport.requests.isEmpty)
    }

    @Test func aKeyIsOneTo256CharactersAndDoesNotStartWithShortcut() throws {
        #expect(throws: ShortcutError.self) { _ = try AgentSession.IdempotencyKey("") }
        #expect(throws: ShortcutError.self) { _ = try AgentSession.IdempotencyKey(String(repeating: "k", count: 257)) }
        #expect(throws: ShortcutError.self) { _ = try AgentSession.IdempotencyKey("shortcut:turn-1") }
        #expect(try AgentSession.IdempotencyKey(String(repeating: "k", count: 256)).value.count == 256)
        #expect(try AgentSession.IdempotencyKey("turn-3-reply").description == "turn-3-reply")
    }

    @Test func aNewKeyIsNotTheSameAsTheLastOne() {
        #expect(AgentSession.IdempotencyKey() != AgentSession.IdempotencyKey())
    }

    // MARK: - What the API refuses

    @Test(arguments: [
        "Activity belongs to an outdated turn.",
        "This question is no longer awaiting a reply.",
        "Idempotency key already used with different activity content.",
        "Session has already finished; there is nothing to stop.",
    ])
    func aConflictCarriesTheAPIsReason(message: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"\#(message)"}"#, status: 409))

        await #expect(
            throws: ShortcutError.conflict(.init(method: "POST", path: path, status: 409, message: message))
        ) {
            _ = try await session(transport).prompt(
                try .message("hi"), turn: 1, idempotencyKey: key)
        }
    }

    @Test func anAgentsTokenAndAMissingSessionAreForbiddenAndNotFound() async throws {
        let forbidden = MockTransport()
        forbidden.script(.init(), reply: .json(#"{"message":"Only people can prompt a session."}"#, status: 403))
        let missing = MockTransport()
        missing.script(.init(), reply: .json(#"{"message":"Session not found."}"#, status: 404))

        await #expect(throws: ShortcutError.self) {
            _ = try await session(forbidden).prompt(
                try .message("hi"), turn: 1, idempotencyKey: key)
        }
        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "POST", path: path, status: 404, message: "Session not found."))
        ) {
            _ = try await session(missing).prompt(
                try .message("hi"), turn: 1, idempotencyKey: key)
        }
    }
}
