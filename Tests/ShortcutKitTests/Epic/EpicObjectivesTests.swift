import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicObjectivesTests {
    private let slimFields = "id,name,app_url,uri"

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/objectives` takes `limit`, `cursor`,
    /// `order_by` (`updated_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and `fields`, and
    /// answers a page of `ObjectiveSlim`: `id`, `name`, `app_url`, `uri` and `entity_type`.
    /// Observed against a live workspace: the same slim shape, `total_items` is the whole count and the page size is 10
    /// when no `limit` is sent.
    /// Observed: Fixtures/epics/objectives.first-page.json, written to that shape and not recorded.
    /// Discrepancy: none known.
    @Test func anEpicsObjectivesAreSlimAndListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/objectives.first-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).objectives.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/objectives",
            query: ["fields": slimFields]
        )
        #expect(page.items.map(\.name) == ["Onboarding objective", "Backlog health"])
        #expect(page.items[0].id.rawValue == 101)
        #expect(page.items[0].appURL.path == "/acme/milestone/101")
        #expect(page.nextCursor == "objective-cursor-two")
        #expect(page.total == 3)
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/objectives.last-page", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).objectives.list(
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
        transport.script(.init(), reply: try .fixture("epics/objectives.last-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).objectives.list(after: "objective-cursor-two")

        expectRequest(
            transport.requests.first, query: ["cursor": "objective-cursor-two", "fields": slimFields])
        #expect(page.items.map(\.name) == ["Retirement plan"])
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("epics/objectives.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=objective-cursor-two") == true }),
            reply: try .fixture("epics/objectives.last-page", in: .module))

        var names: [String] = []
        for try await objective in testClient(transport).epics(Epic.ID(101)).objectives.all(limit: 2) {
            names.append(objective.name)
        }

        #expect(names == ["Onboarding objective", "Backlog health", "Retirement plan"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": slimFields])
        expectRequest(transport.requests[1], query: ["cursor": "objective-cursor-two", "fields": slimFields])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/objectives.last-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).objectives.list(EpicObjectiveName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["Retirement plan"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).epics(Epic.ID(101)).objectives.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/epics/999/objectives", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(Epic.ID(999)).objectives.list()
        }
    }
}

/// A model of the tests' own: just an objective's name.
@Entity(Objective.Field.self)
private struct EpicObjectiveName {
    let id: Objective.ID
    let name: String
}
