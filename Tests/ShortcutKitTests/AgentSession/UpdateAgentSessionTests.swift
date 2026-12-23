import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateAgentSessionTests {
    private let path = "/api/v4/acme/agent-sessions/00000000-0000-4000-8000-000000000501"
    private let sessionID = AgentSession.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000501")!)

    private func session(_ transport: MockTransport) -> AgentSessions.ByID {
        testClient(transport).agentSessions(sessionID)
    }

    private func ok() throws -> MockTransport {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/get", in: .module))
        return transport
    }

    // MARK: - What is sent

    /// Spec: `PATCH /api/v4/{workspace-slug}/agent-sessions/{agent-session-id}` takes a required `version`, and `plan`
    /// and `external_urls`, which each replace the whole list. It answers `200` with the session.
    @Test func thePlanReplacesTheWholePlanAndTheVersionIsAlwaysSent() async throws {
        let transport = try ok()
        let plan: [AgentSession.Update.PlanItem] = [
            .init(content: "Read the Story", status: .completed),
            .init(content: "Create the export Story", status: .inProgress),
        ]

        let updated = try await session(transport).update(with: .init(plan: .set(plan)), version: 7)

        expectRequest(
            transport.requests.first, method: "PATCH", path: path, query: [:],
            json: """
                {"version":7,"plan":[{"content":"Read the Story","status":"completed"},\
                {"content":"Create the export Story","status":"in_progress"}]}
                """)
        #expect(updated.version == 7)
    }

    @Test(arguments: [
        (AgentSession.Update.PlanItem.Status.pending, "pending"),
        (.inProgress, "in_progress"),
        (.completed, "completed"),
        (.cancelled, "canceled"),
    ])
    func eachStatusIsSentAsTheAPIWritesIt(status: AgentSession.Update.PlanItem.Status, wire: String) async throws {
        let transport = try ok()

        _ = try await session(transport).update(
            with: .init(plan: .set([.init(content: "Step", status: status)])), version: 1)

        expectRequest(transport.requests.first, json: #"{"version":1,"plan":[{"content":"Step","status":"\#(wire)"}]}"#)
    }

    @Test func theLinksReplaceTheWholeListAndALeftOutFieldIsNotSent() async throws {
        let transport = try ok()
        let link = AgentSession.Update.ExternalURL(label: "Pull request", url: URL(string: "https://github.com/acme/billing/pull/42")!)

        _ = try await session(transport).update(with: .init(externalURLs: .set([link])), version: 8)

        expectRequest(
            transport.requests.first,
            json: #"{"version":8,"external_urls":[{"label":"Pull request","url":"https://github.com/acme/billing/pull/42"}]}"#
        )
    }

    @Test func anEmptyListClearsAndBothFieldsCanBeSetTogether() async throws {
        let transport = try ok()

        _ = try await session(transport).update(with: .init(plan: .set([]), externalURLs: .set([])), version: 9)

        expectRequest(transport.requests.first, json: #"{"version":9,"plan":[],"external_urls":[]}"#)
    }

    // MARK: - Rejected before anything is sent

    @Test func aFieldOutsideWhatTheAPIAcceptsIsRejectedBeforeAnythingIsSent() async throws {
        let transport = try ok()
        let step = AgentSession.Update.PlanItem(content: "Step", status: .pending)
        let link = { (label: String, url: String) in
            AgentSession.Update.ExternalURL(label: label, url: URL(string: url)!)
        }

        let updates: [AgentSession.Update] = [
            .init(plan: .set(Array(repeating: step, count: 101))),
            .init(plan: .set([.init(content: String(repeating: "a", count: 2049), status: .pending)])),
            .init(externalURLs: .set((1...21).map { link("Link", "https://example.com/\($0)") })),
            .init(externalURLs: .set([link(String(repeating: "a", count: 129), "https://example.com/1")])),
            .init(externalURLs: .set([link("One", "https://example.com/1"), link("Two", "https://example.com/1")])),
        ]

        for update in updates {
            await #expect(throws: ShortcutError.self) {
                _ = try await session(transport).update(with: update, version: 1)
            }
        }
        #expect(transport.requests.isEmpty)
    }

    @Test func theLimitsThemselvesAreAccepted() async throws {
        let transport = try ok()
        let plan = Array(repeating: AgentSession.Update.PlanItem(content: String(repeating: "a", count: 2048), status: .pending), count: 100)
        let links = (1...20).map {
            AgentSession.Update.ExternalURL(label: String(repeating: "a", count: 128), url: URL(string: "https://example.com/\($0)")!)
        }

        _ = try await session(transport).update(with: .init(plan: .set(plan), externalURLs: .set(links)), version: 1)

        #expect(transport.requests.count == 1)
    }

    // MARK: - What the API refuses

    @Test(arguments: [
        (403, "An agent installation token is required."),
        (404, "Session not found."),
        (409, "Session has changed; reload before updating."),
    ])
    func eachRefusalIsItsOwnError(status: Int, message: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"\#(message)"}"#, status: status))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await session(transport).update(with: .init(plan: .set([])), version: 1)
        }

        let expected = ShortcutError.Response(method: "PATCH", path: path, status: status, message: message)
        switch (status, error) {
        case (403, .forbidden(expected)?), (404, .notFound(expected)?), (409, .conflict(expected)?):
            break
        default:
            Issue.record("Unexpected error for \(status): \(String(describing: error))")
        }
    }
}
