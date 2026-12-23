import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct AgentActivityTests {
    private let path = "/api/v4/acme/agent-sessions/00000000-0000-4000-8000-000000000501/activities"
    private let sessionID = AgentSession.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000501")!)

    private func activities(_ transport: MockTransport) -> AgentSessions.Activities {
        testClient(transport).agentSessions(sessionID).activities
    }

    /// Spec: `GET /api/v4/{workspace-slug}/agent-sessions/{agent-session-id}/activities` takes `after`, the sequence of
    /// the last activity read, and `limit`. It answers `data` and `next_cursor`, oldest first, and takes no `fields`.
    @Test func theActivitiesOfASessionAreReadOldestFirstWithTheirContent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.first-page", in: .module))

        let page = try await activities(transport).list()

        expectRequest(transport.requests.first, method: "GET", path: path, query: [:])
        #expect(page.items.map(\.sequence) == [1, 2, 3, 4])
        #expect(page.nextCursor == "4")

        #expect(page.items[0].content == .prompt("@triage-bot can you split this Story into smaller ones?"))
        #expect(page.items[0].sessionID == sessionID)
        #expect(page.items[0].turn == 1)
        #expect(page.items[0].signal == nil)
        #expect(page.items[0].inReplyTo == nil)
        #expect(page.items[1].content == .thought("Reading the Story and the Stories linked to it."))
        #expect(page.items[1].isEphemeral)
        #expect(page.items[1].isSuperseded)
        #expect(!page.items[0].isEphemeral)
        #expect(
            page.items[2].content
                == .action(
                    .init(
                        action: "Created Story", parameter: "Add CSV export to the billing page",
                        result: "Created SC-125.")))
        #expect(page.items[3].content == .elicitation("Where should the new Stories go?"))
    }

    @Test func aSelectOffersTheOptionsAndAnAuthOffersTheLink() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("after=4") == true }),
            reply: try .fixture("agent-sessions/activities.last-page", in: .module))
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.first-page", in: .module))

        let first = try await activities(transport).list()
        let last = try await activities(transport).list(after: try #require(first.nextCursor))

        #expect(
            first.items[3].signal
                == .select([
                    .init(label: "Current Iteration", value: "current"),
                    .init(label: "Backlog", value: "backlog"),
                ]))
        #expect(last.items[1].signal == .auth(URL(string: "https://agent.example.com/connect/github?session=1")!))
    }

    @Test func aPromptThatAnswersAQuestionNamesItAndAStopIsASignal() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.last-page", in: .module))

        let page = try await activities(transport).list(after: 4)

        #expect(
            page.items[0].inReplyTo
                == AgentActivity.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000604")!))
        #expect(page.items[0].turn == 2)
        #expect(page.items[2].signal == .stop)
        #expect(page.items[3].content == .response("I split this Story into SC-124 and SC-125."))
        #expect(page.items[4].content == .error("I couldn't read the linked design document."))
        #expect(page.nextCursor == nil)
    }

    /// Spec: a later page is asked for with `after`, which is not `cursor`.
    @Test func aLaterPageIsAskedForWithAfterAndKeepsTheLimit() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.last-page", in: .module))

        _ = try await activities(transport).list(after: "4", limit: 50)

        expectRequest(transport.requests.first, method: "GET", path: path, query: ["after": "4", "limit": "50"])
    }

    @Test func theLimitIsSentOnAFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.empty", in: .module))

        let page = try await activities(transport).list(limit: 10)

        expectRequest(transport.requests.first, query: ["limit": "10"])
        #expect(page.items.isEmpty)
    }

    @Test func allFollowsTheSequenceToTheLastPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("after=4") == true }),
            reply: try .fixture("agent-sessions/activities.last-page", in: .module))
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.first-page", in: .module))

        var sequence: [Int] = []
        for try await activity in activities(transport).all() {
            sequence.append(activity.sequence)
        }

        #expect(sequence == Array(1...9))
    }

    @Test func aLimitOutsideTheRangeIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()
        let activities = activities(transport)

        await #expect(throws: ShortcutError.self) { _ = try await activities.list(limit: 0) }
        await #expect(throws: ShortcutError.self) { _ = try await activities.list(after: "1", limit: 101) }
        await #expect(throws: ShortcutError.self) { for try await _ in activities.all(limit: 101) {} }
        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingSessionIsNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Session not found."}"#, status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: path, status: 404, message: "Session not found."))
        ) {
            _ = try await activities(transport).list()
        }
    }

    @Test func aTypeAndASignalTheSDKDoesNotKnowDoNotFailThePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.unknown-values", in: .module))

        let page = try await activities(transport).list()

        #expect(page.items[0].content == .unknown(type: "plan_update"))
        #expect(page.items[0].signal == .unknown("ring"))
    }

    @Test func aSelectWithoutOptionsFailsToDecode() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/activities.select-without-options", in: .module))

        await #expect(throws: ShortcutError.self) {
            _ = try await activities(transport).list()
        }
    }
}
