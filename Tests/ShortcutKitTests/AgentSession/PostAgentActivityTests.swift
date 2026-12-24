import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct PostAgentActivityTests {
    private let path = "/api/v4/acme/agent-sessions/00000000-0000-4000-8000-000000000501/activities"
    private let sessionID = AgentSession.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000501")!)
    private let key = AgentSession.IdempotencyKey()

    private func activities(_ transport: MockTransport) -> AgentSessions.Activities {
        testClient(transport).agentSessions(sessionID).activities
    }

    private func created() throws -> MockTransport {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/activity.created", in: .module, status: 201))
        return transport
    }

    private func send(_ draft: AgentActivity.Draft, on transport: MockTransport) async throws -> AgentActivity {
        try await activities(transport).post(draft, turn: 2, idempotencyKey: key)
    }

    // MARK: - What is sent

    /// Spec: `POST /api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/activities` takes `idempotency_key`,
    /// `turn` and `content`, which are required, `ephemeral` for a thought or an action, and `signal` and
    /// `signal_metadata` for a question. It answers `201` with the stored activity.
    @Test func anEphemeralThoughtIsSentWithItsFlagAndTheStoredActivityIsRead() async throws {
        let transport = try created()

        let posted = try await send(
            try .thought("Reading the Story and the Stories linked to it.", isEphemeral: true), on: transport)

        expectRequest(
            transport.requests.first, method: "POST", path: path, query: [:],
            json: """
                {"idempotency_key":"\(key)","turn":2,"ephemeral":true,\
                "content":{"type":"thought","body":"Reading the Story and the Stories linked to it."}}
                """)
        #expect(posted.sequence == 14)
        #expect(posted.isEphemeral)
        #expect(posted.content == .thought("Reading the Story and the Stories linked to it."))
    }

    @Test func aThoughtThatIsNotEphemeralLeavesTheFlagOut() async throws {
        let transport = try created()

        _ = try await send(try .thought("Thinking."), on: transport)

        expectRequest(
            transport.requests.first,
            json: #"{"idempotency_key":"\#(key)","turn":2,"content":{"type":"thought","body":"Thinking."}}"#)
    }

    @Test func anActionSendsWhatItDidToWhatAndTheResult() async throws {
        let transport = try created()

        _ = try await send(
            try .action("Created Story", on: "Add CSV export", result: "Created SC-125."), on: transport)

        expectRequest(
            transport.requests.first,
            json: """
                {"idempotency_key":"\(key)","turn":2,"content":{"type":"action","action":"Created Story",\
                "parameter":"Add CSV export","result":"Created SC-125."}}
                """)
    }

    @Test func anActionWithNoResultLeavesTheResultOut() async throws {
        let transport = try created()

        _ = try await send(try .action("Opened", on: "the Story", isEphemeral: true), on: transport)

        expectRequest(
            transport.requests.first,
            json: """
                {"idempotency_key":"\(key)","turn":2,"ephemeral":true,\
                "content":{"type":"action","action":"Opened","parameter":"the Story"}}
                """)
    }

    @Test func aQuestionAnsweredInWordsHasNoSignal() async throws {
        let transport = try created()

        _ = try await send(try .question("Where should the new Stories go?"), on: transport)

        expectRequest(
            transport.requests.first,
            json: """
                {"idempotency_key":"\(key)","turn":2,\
                "content":{"type":"elicitation","body":"Where should the new Stories go?"}}
                """)
    }

    @Test func aQuestionWithChoicesSendsASelectSignalWithTheOptions() async throws {
        let transport = try created()
        let choices: [AgentActivity.Signal.Option] = [
            .init(label: "Current Iteration", value: "current"), .init(label: "Backlog", value: "backlog"),
        ]

        _ = try await send(try .question("Where should the new Stories go?", choices: choices), on: transport)

        expectRequest(
            transport.requests.first,
            json: """
                {"idempotency_key":"\(key)","turn":2,\
                "content":{"type":"elicitation","body":"Where should the new Stories go?"},\
                "signal":"select","signal_metadata":{"options":[{"label":"Current Iteration","value":"current"},\
                {"label":"Backlog","value":"backlog"}]}}
                """)
    }

    @Test func aQuestionThatAsksForASignInSendsAnAuthSignalWithTheUrl() async throws {
        let transport = try created()
        let url = URL(string: "https://agent.example.com/connect/github?session=1")!

        _ = try await send(try .question("Connect your GitHub account.", signInAt: url), on: transport)

        expectRequest(
            transport.requests.first,
            json: """
                {"idempotency_key":"\(key)","turn":2,"content":{"type":"elicitation","body":"Connect your GitHub account."},\
                "signal":"auth","signal_metadata":{"url":"https://agent.example.com/connect/github?session=1"}}
                """)
    }

    @Test func aResponseAndAnErrorAreSentAsTheirType() async throws {
        let response = try created()
        let failure = try created()

        _ = try await send(try .response("Done."), on: response)
        _ = try await send(try .error("I couldn't read the design."), on: failure)

        expectRequest(
            response.requests.first,
            json: #"{"idempotency_key":"\#(key)","turn":2,"content":{"type":"response","body":"Done."}}"#)
        expectRequest(
            failure.requests.first,
            json: #"{"idempotency_key":"\#(key)","turn":2,"content":{"type":"error","body":"I couldn't read the design."}}"#
        )
    }

    // MARK: - Rejected before anything is sent

    @Test func aFieldOutsideItsLimitIsRejectedWhenTheDraftIsMade() throws {
        let long = { (count: Int) in String(repeating: "a", count: count) }
        let url = URL(string: "https://example.com/connect")!
        let twentyOne = (1...21).map { AgentActivity.Signal.Option(label: "L", value: "v\($0)") }

        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.thought("") }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.response(long(32_769)) }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.error("") }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.question("") }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.action(long(513), on: "x") }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.action("x", on: long(8193)) }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.action("x", on: "y", result: long(32_769)) }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.question("Which?", choices: []) }
        #expect(throws: ShortcutError.self) { _ = try AgentActivity.Draft.question("Which?", choices: twentyOne) }
        #expect(throws: ShortcutError.self) {
            _ = try AgentActivity.Draft.question("Which?", choices: [.init(label: long(257), value: "a")])
        }
        #expect(throws: ShortcutError.self) {
            _ = try AgentActivity.Draft.question("Which?", choices: [.init(label: "a", value: long(1025))])
        }
        #expect(throws: ShortcutError.self) {
            _ = try AgentActivity.Draft.question(
                "Which?", choices: [.init(label: "a", value: "same"), .init(label: "b", value: "same")])
        }
        #expect(throws: ShortcutError.self) {
            _ = try AgentActivity.Draft.question("Sign in", signInAt: URL(string: "http://example.com/connect")!)
        }
        #expect(throws: ShortcutError.self) {
            _ = try AgentActivity.Draft.question("Sign in", signInAt: URL(string: "https://example.com/\(long(2048))")!)
        }
        #expect(throws: Never.self) {
            _ = try AgentActivity.Draft.question("Which?", choices: (1...20).map { .init(label: long(256), value: "v\($0)") })
            _ = try AgentActivity.Draft.action(long(512), on: long(8192), result: long(32_768))
            _ = try AgentActivity.Draft.question("Sign in", signInAt: url)
        }
    }

    @Test func everyFieldOutsideItsLimitIsNamed() throws {
        let error = #expect(throws: ShortcutError.self) {
            _ = try AgentActivity.Draft.action(String(repeating: "a", count: 513), on: String(repeating: "a", count: 8193))
        }

        guard case .validation(let fields?, nil)? = error else {
            Issue.record("Expected a validation error that names fields")
            return
        }

        #expect(fields.map(\.name) == ["action", "parameter"])
    }

    @Test func aTurnBelowOneIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await activities(transport).post(try .response("Done."), turn: 0, idempotencyKey: key)
        }
        #expect(transport.requests.isEmpty)
    }

    // MARK: - What the API refuses

    @Test(arguments: [
        (403, "An agent installation token is required."),
        (404, "Session not found."),
        (409, "Activity belongs to an outdated turn."),
        (409, "A completed turn requires a new human prompt."),
        (409, "Stop requested; only a final response or error is accepted."),
        (409, "Session is closed."),
        (409, "Idempotency key already used with different activity content."),
    ])
    func eachRefusalIsItsOwnError(status: Int, message: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"\#(message)"}"#, status: status))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await send(try .response("Done."), on: transport)
        }

        let expected = ShortcutError.Response(method: "POST", path: path, status: status, message: message)
        switch (status, error) {
        case (403, .forbidden(expected)?), (404, .notFound(expected)?), (409, .conflict(expected)?):
            break
        default:
            Issue.record("Unexpected error for \(status): \(String(describing: error))")
        }
    }
}
