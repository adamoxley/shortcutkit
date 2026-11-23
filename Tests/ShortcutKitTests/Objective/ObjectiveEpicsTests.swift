import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ObjectiveEpicsTests {
    private let slimFields = "id,name,app_url,uri"

    /// Spec: `GET /api/v4/{workspace-slug}/objectives/{objective-public-id}/epics` takes `limit`, `cursor`,
    /// `order_by` (`updated_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and `fields`, and
    /// answers a page of `EpicSlim`: `id`, `name`, `app_url`, `uri` and `entity_type`.
    /// Observed against a live workspace: the same slim shape, `total_items` is the whole count and the page size is 10
    /// when no `limit` is sent.
    /// Observed: Fixtures/objectives/epics.first-page.json, written to that shape and not recorded.
    /// Discrepancy: none known.
    @Test func anObjectivesEpicsAreSlimAndListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/epics.first-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).epics.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/objectives/901/epics",
            query: ["fields": slimFields]
        )
        #expect(page.items.map(\.name) == ["Launch the new onboarding", "Tidy the backlog"])
        #expect(page.items[0].id.rawValue == 101)
        #expect(page.items[0].appURL.path == "/acme/epic/101")
        #expect(page.nextCursor == "epic-cursor-two")
        #expect(page.total == 3)
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/epics.last-page", in: .module))

        _ = try await testClient(transport).objectives(Objective.ID(901)).epics.list(
            limit: 5, order: .descending(.updatedAt), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "updated_at", "order_dir": "desc", "filter": "include_archived",
                "fields": slimFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/epics.last-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).epics.list(after: "epic-cursor-two")

        expectRequest(
            transport.requests.first, query: ["cursor": "epic-cursor-two", "fields": slimFields])
        #expect(page.items.map(\.name) == ["Retire the old flow"])
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("objectives/epics.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=epic-cursor-two") == true }),
            reply: try .fixture("objectives/epics.last-page", in: .module))

        var names: [String] = []
        for try await epic in testClient(transport).objectives(Objective.ID(901)).epics.all(limit: 2) {
            names.append(epic.name)
        }

        #expect(names == ["Launch the new onboarding", "Tidy the backlog", "Retire the old flow"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": slimFields])
        expectRequest(transport.requests[1], query: ["cursor": "epic-cursor-two", "fields": slimFields])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/epics.last-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).epics.list(ObjectiveEpicName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["Retire the old flow"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(901)).epics.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingObjectiveMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/objectives/999/epics", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(999)).epics.list()
        }
    }
}

/// A model of the tests' own: just an epic's name.
@Entity(Epic.Field.self)
private struct ObjectiveEpicName {
    let id: Epic.ID
    let name: String
}
