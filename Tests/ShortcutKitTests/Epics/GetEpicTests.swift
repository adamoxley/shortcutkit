import Foundation
import ShortcutKit
import Testing

@Suite struct GetEpicTests {
    private let detailFields =
        "id,name,description,epic_state,healths,stories,owners,followers,comments,objectives,updated_at,completed_at,"
        + "app_url,archived,started,completed,deadline,planned_start_date,started_at,requester,labels,teams"

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}`, operation `getEpic`, answers `{"entity": {...}}`.
    /// Observed: Fixtures/epics/get.ok.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anEpicDecodesWithANullDeadlineAndANullRequester() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        let epic = try await testClient(transport).epics(Epic.ID(101)).get(.fields(.detail))

        #expect(epic.id.rawValue == 101)
        #expect(epic.name == "Launch the new onboarding")
        #expect(epic.appURL?.absoluteString == "https://app.shortcut.com/acme/epic/101")
        #expect(epic.isArchived == false)
        #expect(epic.isStarted == true)
        #expect(epic.isCompleted == false)
        #expect(epic.state?.kind == .started)
        #expect(epic.deadline == nil)
        #expect(epic.requester == nil)
        #expect(epic.plannedStartDate != nil)
        #expect(epic.startedAt != nil)
        #expect(epic.completedAt == nil)
        #expect(epic.owners?.items.first?.name == "Ada Example")
        #expect(epic.labels?.items.first?.name == "growth")
        #expect(epic.labels?.total == 2)
        #expect(epic.teams?.items.first?.name == "Platform")
    }

    @Test func theRequestAsksForTheEpicByIDWithTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).get(.fields(.detail))

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epics/101", query: ["fields": detailFields])
    }

    @Test func withNoShapeGivenOnlyTheSlimFieldsAreAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).get()

        expectRequest(
            transport.requests.first, path: "/api/v4/acme/epics/101", query: ["fields": "id,name,app_url,uri"])
    }

    @Test func aFewFieldsAreAskedForInTheOrderTheEnumDeclaresThem() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).get(.fields([.mentionedMembers, .externalID, .name]))

        expectRequest(
            transport.requests.first, query: ["fields": "id,name,external_id,mentioned_members"])
    }

    @Test func allLeavesTheFieldsParameterOutSoTheAPIReturnsEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).get(.fields(.all))

        expectRequest(transport.requests.first, path: "/api/v4/acme/epics/101", query: [:])
    }

    @Test func aFieldThatWasNotAskedForReadsAsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":101,"name":"Only a name"}}"#))

        let epic = try await testClient(transport).epics(Epic.ID(101)).get(.fields([.name]))

        #expect(epic.name == "Only a name")
        #expect(epic.owners == nil)
        #expect(epic.deadline == nil)
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).epics(Epic.ID(999)).get()
        }
    }

    @Test func aResponseWithoutAnEntityIsADecodingError() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"id":101}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(Epic.ID(101)).get()
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }
}
