import Foundation
import ShortcutKit
import Testing

@Suite struct GetEpicTests {
    private let fields = Epic.Detail.fields.joined(separator: ",")

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}`, operation `getEpic`, answers `{"entity": {...}}`.
    /// Observed: Fixtures/epics/get.ok.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anEpicDecodesIntoItsDetailIncludingANullDeadlineAndANullRequester() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        let epic = try await testClient(transport).epics.get(Epic.ID(101))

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

    @Test func theRequestAsksForTheEpicByIdWithTheFieldsOfTheDetail() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics.get(Epic.ID(101))

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epics/101", query: ["fields": fields])
    }

    @Test func theDetailRequestsEverythingTheSummaryDoes() {
        #expect(Epic.Detail.fields.starts(with: Epic.Summary.fields))
        #expect(Epic.Detail.fields.contains("requester"))
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).epics.get(Epic.ID(999))
        }
    }

    @Test func aResponseWithoutAnEntityIsADecodingError() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"id":101}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics.get(Epic.ID(101))
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }
}
