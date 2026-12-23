import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct AgentSessionReadTests {
    private let listPath = "/api/v4/acme/agent-sessions"
    private let sessionID = AgentSession.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000501")!)

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/agent-sessions` takes a required `entity_type` (`story` or `epic`) and
    /// `entity_id`, and `cursor` and `limit`. It answers `data` and `next_cursor`, and takes no `fields`.
    @Test func listingTheSessionsOnAStoryNamesTheStoryAndReadsEachSession() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/list.first-page", in: .module))

        let page = try await testClient(transport).agentSessions.list(on: .story(Story.ID(123)))

        expectRequest(
            transport.requests.first, method: "GET", path: listPath,
            query: ["entity_type": "story", "entity_id": "123"])
        #expect(page.items.count == 2)
        #expect(page.nextCursor == "812")

        let session = page.items[0]
        #expect(session.id == sessionID)
        #expect(session.target == .story(Story.ID(123)))
        #expect(session.status == .active)
        #expect(session.turn == 2)
        #expect(session.version == 7)
        #expect(session.threadCommentID == Comment.ID(456))
        #expect(session.agentMemberID.rawValue.uuidString == "00000000-0000-4000-8000-000000000300")
        #expect(session.installationID.rawValue.uuidString == "00000000-0000-4000-8000-000000000200")
        #expect(session.plan.map(\.status) == [.completed, .inProgress, .pending, .cancelled])
        #expect(session.plan.first?.content == "Read the Story and its links")
        #expect(session.externalURLs.first?.label == "Pull request")
        #expect(session.externalURLs.first?.url.absoluteString == "https://github.com/acme/billing/pull/42")
        #expect(session.closedReason == nil)
        #expect(session.acknowledgedAt != nil)
        #expect(session.stopRequestedAt == nil)
        #expect(session.createdAt < session.updatedAt || session.createdAt == session.updatedAt)
    }

    @Test func aSessionOnAnEpicAndAClosedSessionAreRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/list.first-page", in: .module))

        let page = try await testClient(transport).agentSessions.list(on: .epic(Epic.ID(31)))

        expectRequest(transport.requests.first, query: ["entity_type": "epic", "entity_id": "31"])
        #expect(page.items[1].target == .epic(Epic.ID(31)))
        #expect(page.items[1].threadCommentID == nil)
        #expect(page.items[1].status == .complete)
        #expect(page.items[1].closedReason == .accessRevoked)
    }

    @Test func aStoryWithNoSessionsIsAnEmptyPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/list.empty", in: .module))

        let page = try await testClient(transport).agentSessions.list(on: .story(Story.ID(1)))

        #expect(page.items.isEmpty)
        #expect(page.nextCursor == nil)
    }

    @Test func theLimitIsSent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/list.last-page", in: .module))

        _ = try await testClient(transport).agentSessions.list(on: .story(Story.ID(123)), limit: 25)

        expectRequest(
            transport.requests.first, query: ["entity_type": "story", "entity_id": "123", "limit": "25"])
    }

    /// Spec: the list cannot be read without `entity_type` and `entity_id`, so a later page sends them with `cursor`.
    @Test func aLaterPageSendsTheTargetAndTheLimitAgainWithTheCursor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/list.last-page", in: .module))

        let page = try await testClient(transport).agentSessions.list(
            on: .story(Story.ID(123)), after: "812", limit: 25)

        expectRequest(
            transport.requests.first, method: "GET", path: listPath,
            query: ["entity_type": "story", "entity_id": "123", "limit": "25", "cursor": "812"])
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsTheCursorToTheLastPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=812") == true }),
            reply: try .fixture("agent-sessions/list.last-page", in: .module))
        transport.script(.init(), reply: try .fixture("agent-sessions/list.first-page", in: .module))

        var count = 0
        for try await _ in testClient(transport).agentSessions.all(on: .story(Story.ID(123))) {
            count += 1
        }

        #expect(count == 3)
        #expect(transport.requests.count == 2)
    }

    @Test func aLimitOutsideTheRangeIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()
        let sessions = testClient(transport).agentSessions

        await #expect(throws: ShortcutError.self) {
            _ = try await sessions.list(on: .story(Story.ID(1)), limit: 0)
        }
        await #expect(throws: ShortcutError.self) {
            _ = try await sessions.list(on: .story(Story.ID(1)), limit: 101)
        }
        await #expect(throws: ShortcutError.self) {
            for try await _ in sessions.all(on: .epic(Epic.ID(1)), limit: 101) {}
        }
        #expect(transport.requests.isEmpty)
    }

    @Test func aStoryOrEpicThatDoesNotExistIsNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Session entity not found."}"#, status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: listPath, status: 404, message: "Session entity not found."))
        ) {
            _ = try await testClient(transport).agentSessions.list(on: .story(Story.ID(99_999_999)))
        }
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/agent-sessions/{agent-session-id}` answers the session itself, with no
    /// `entity` wrapper, and takes no query.
    @Test func gettingASessionReadsItAndSendsNoQuery() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/get", in: .module))

        let session = try await testClient(transport).agentSessions(sessionID).get()

        expectRequest(
            transport.requests.first, method: "GET",
            path: "\(listPath)/00000000-0000-4000-8000-000000000501", query: [:])
        #expect(session.id == sessionID)
        #expect(session.version == 7)
    }

    @Test func aMissingSessionIsNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Session not found."}"#, status: 404))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).agentSessions(sessionID).get()
        }
    }

    // MARK: - Values the SDK does not know

    @Test func aStatusAClosedReasonAndAPlanStatusTheSDKDoesNotKnowDoNotFailTheRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/get.unknown-values", in: .module))

        let session = try await testClient(transport).agentSessions(sessionID).get()

        #expect(session.status == .unknown("paused"))
        #expect(session.closedReason == .unknown("expired"))
        #expect(session.plan.first?.status == .unknown("blocked"))
        #expect(session.status.rawValue == "paused")
    }

    @Test func aSessionOnSomethingOtherThanAStoryOrEpicFailsToDecode() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/get.unknown-target", in: .module))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).agentSessions(sessionID).get()
        }
    }

    @Test func aFailedDeliveryAndAStopRequestAreRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/get.failed-delivery", in: .module))

        let session = try await testClient(transport).agentSessions(sessionID).get()

        #expect(session.lastDeliveryError == "The webhook URL answered 500.")
        #expect(session.lastDeliveryFailedAt != nil)
        #expect(session.stopRequestedAt != nil)
    }
}
