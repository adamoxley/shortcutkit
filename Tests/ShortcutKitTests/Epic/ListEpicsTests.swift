import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ListEpicsTests {
    private let fields =
        "id,name,description,epic_state,healths,stories,owners,followers,comments,objectives,updated_at,completed_at"

    /// Spec: `GET /api/v4/{workspace-slug}/epics`, operation `listEpics`.
    /// Observed: Fixtures/epics/list.first-page.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response. How `fields` selects the embedded lists is unconfirmed.
    @Test func aFirstPageDecodesIntoSummariesWithTheirEmbeddedLists() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "GET"), reply: try .fixture("epics/list.first-page", in: .module))

        let page = try await testClient(transport).epics.list(EpicSummary.self)

        #expect(page.items.map(\.id.rawValue) == [101, 102])
        #expect(page.total == 3)
        #expect(page.nextCursor == "cursor-two")

        let first = try #require(page.items.first)
        #expect(first.name == "Launch the new onboarding")
        #expect(first.epicState?.name == "In Progress")
        #expect(first.epicState?.type == .started)
        #expect(first.healths?.items.first?.status == .atRisk)
        #expect(first.healths?.total == 4)
        #expect(first.stories?.items.map(\.name) == ["Draft the welcome email", "Build the checklist"])
        #expect(first.stories?.total == 12)
        #expect(first.owners?.items.first?.name == "Ada Example")
        #expect(first.owners?.items.first?.id.rawValue == UUID(uuidString: "00000000-0000-4000-8000-000000000001"))
        #expect(first.followers?.total == 5)
        #expect(first.comments?.items.first?.text == "Looks good to me.")
        #expect(first.objectives?.items.first?.name == "Grow activation")
        #expect(first.completedAt == nil)
        #expect(first.updatedAt != nil)

        let second = try #require(page.items.last)
        #expect(second.description == "")
        #expect(second.owners?.items.isEmpty == true)
        #expect(second.healths?.items.isEmpty == true)
        #expect(second.completedAt != nil)
    }

    @Test func aFirstPageSendsItsOptionsAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.first-page", in: .module))

        _ = try await testClient(transport).epics.list(
            EpicSummary.self, limit: 25, order: .ascending(.updatedAt), archived: .include)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics",
            query: [
                "limit": "25", "order_by": "updated_at", "order_dir": "asc", "filter": "include_archived",
                "fields": fields,
            ]
        )
    }

    @Test func withNoShapeGivenAListAsksForAFullEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.first-page", in: .module))

        _ = try await testClient(transport).epics.list()

        expectRequest(transport.requests.first, path: "/api/v4/acme/epics", query: ["fields": everyEpicField])
    }

    @Test func withNoOptionsOnlyTheFieldsAreSent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.first-page", in: .module))

        _ = try await testClient(transport).epics.list(EpicSummary.self)

        expectRequest(transport.requests.first, path: "/api/v4/acme/epics", query: ["fields": fields])
    }

    /// Spec: a request that carries a cursor may carry only `cursor` and `fields`; anything else is rejected with 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.next-page", in: .module))

        let page = try await testClient(transport).epics.list(after: "cursor-two", EpicSummary.self)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics",
            query: ["cursor": "cursor-two", "fields": fields]
        )
        #expect(page.items.map(\.id.rawValue) == [103])
        #expect(page.nextCursor == nil)
    }

    @Test(arguments: [0, -1, 101, 1000])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                response: nil
            )
        ) {
            _ = try await testClient(transport).epics.list(EpicSummary.self, limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [1, 100])
    func theEdgesOfTheLimitRangeAreSent(limit: Int) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.next-page", in: .module))

        _ = try await testClient(transport).epics.list(EpicSummary.self, limit: limit)

        expectRequest(transport.requests.first, query: ["limit": String(limit), "fields": fields])
    }

    /// An epic with no `id` cannot be told apart from the others, so the page fails and the epic is never skipped.
    @Test func anEpicWithoutAnIdFailsThePageAndIsNotSkipped() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/list.missing-id", in: .module))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics.list(EpicName.self)
        }

        guard case .decoding(let location)? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }

        #expect(location.contains("id"))
    }

    @Test func aNotFoundMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(.init(method: "GET", path: "/api/v4/acme/epics", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics.list(EpicSummary.self)
        }
    }

    @Test func anUnprocessableRequestMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "GET", path: "/api/v4/acme/epics", status: 422, message: nil))
        ) {
            _ = try await testClient(transport).epics.list(EpicSummary.self)
        }
    }
}
