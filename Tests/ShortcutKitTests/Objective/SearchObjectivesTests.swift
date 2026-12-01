import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SearchObjectivesTests {
    /// Spec: `GET /api/v4/{workspace-slug}/objectives/search`, operation `searchObjectives`, which pages with `next_page_url`
    /// and takes `query`, `limit`, `cursor` and `fields`.
    /// Observed: Fixtures/objectives/search.page-1, -2 and -3, written from the spec shape and not recorded.
    /// Discrepancy: the API accepts the owner, team, state, `is:progress`, `has:` and due operators and finds nothing. Every other
    /// operator was validated against the live API.
    @Test func aFirstPageSendsTheQueryTheLimitAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/search.page-1", in: .module))

        let page = try await testClient(transport).objectives.search(
            .text("activation"), .not(.text("draft")), limit: 25)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/objectives/search",
            query: ["query": "\"activation\" -\"draft\"", "limit": "25", "fields": everyObjectiveField]
        )
        #expect(page.items.map(\.id.rawValue) == [1001])
        #expect(page.nextCursor == "cursor-two")
    }

    @Test func theDateOperatorsRenderAsTheApiReadsThem() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/search.page-1", in: .module))
        let start = CalendarDay(year: 2026, month: 11, day: 21)
        let end = CalendarDay(year: 2026, month: 11, day: 30)

        _ = try await testClient(transport).objectives.search(
            .created(.today), .updated(.yesterday), .started(.from(start)), .completed(.between(start, end)))

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/objectives/search",
            query: [
                "query": "created:today updated:yesterday started:2026-11-21..* completed:2026-11-21..2026-11-30",
                "fields": everyObjectiveField,
            ]
        )
    }

    @Test func aNextPageCarriesOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/search.page-2", in: .module))

        let page = try await testClient(transport).objectives.search(after: "cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/objectives/search",
            query: ["cursor": "cursor-two", "fields": everyObjectiveField]
        )
        #expect(page.items.map(\.id.rawValue) == [1002])
    }

    @Test func aThreePageSearchYieldsEveryMatchInOrder() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("objectives/search.page-1", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try .fixture("objectives/search.page-2", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-three") == true }),
            reply: try .fixture("objectives/search.page-3", in: .module))

        var ids: [Int] = []
        for try await objective in testClient(transport).objectives.all(matching: [.text("launch")], limit: 1) {
            ids.append(objective.id.rawValue)
        }

        #expect(ids == [1001, 1002, 1003])
        #expect(transport.requests.count == 3)
        expectRequest(
            transport.requests[0], query: ["query": "\"launch\"", "limit": "1", "fields": everyObjectiveField])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": everyObjectiveField])
        expectRequest(transport.requests[2], query: ["cursor": "cursor-three", "fields": everyObjectiveField])
    }

    @Test func aModelOfYourOwnSelectsItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/search.page-1", in: .module))

        let page = try await testClient(transport).objectives.search(
            [.not(.raw("is:archived"))], SearchedObjective.self)

        expectRequest(transport.requests.first, query: ["query": "-is:archived", "fields": "id,name"])
        #expect(page.items.first?.name == "Objective 1001")
    }

    @Test func theFilterListsOnlyTheOperatorsAnEpicSearchAccepts() {
        #expect(
            Objective.SearchFilter.operators == [
                "id", "title", "description", "created", "updated", "started", "completed", "archived",
            ])
    }

    @Test func aSearchWithNoFiltersThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "a search needs at least one filter")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.search()
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anInvalidFilterThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query[1]", reason: "a raw filter must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.search(.text("activation"), .raw(""))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideTheRangeThrowsBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.search(.text("activation"), limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aSequenceOfAnInvalidSearchThrowsWhenReadAndSendsNothing() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            for try await _ in testClient(transport).objectives.all(matching: [Objective.SearchFilter]()) {}
        }

        #expect(transport.requests.isEmpty)
    }
}

@Entity(Objective.Field.self)
private struct SearchedObjective {
    let id: Objective.ID
    let name: String
}
