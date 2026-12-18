import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SearchEpicsTests {
    private let adam = SearchSubject.member(mention: "adam")

    /// Spec: `GET /api/v4/{workspace-slug}/epics/search`, operation `searchEpics`, which pages with `next_page_url`
    /// and takes `query`, `limit`, `cursor` and `fields`.
    /// Observed: Fixtures/epics/search.page-1, -2 and -3, written from the spec shape and not recorded.
    /// Discrepancy: the API does not search `planned_start_date`, and accepts `is:backlog` without finding any epic. Every other
    /// operator was validated against the live API.
    @Test func aFirstPageSendsTheQueryTheLimitAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/search.page-1", in: .module))

        let page = try await testClient(transport).epics.search(
            .owner(adam), .progress(.started), limit: 25)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/search",
            query: ["query": "owner:adam is:started", "limit": "25", "fields": everyEpicField]
        )
        #expect(page.items.map(\.id.rawValue) == [301])
        #expect(page.nextCursor == "cursor-two")
    }

    @Test func aNextPageCarriesOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/search.page-2", in: .module))

        let page = try await testClient(transport).epics.search(after: "cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/epics/search",
            query: ["cursor": "cursor-two", "fields": everyEpicField]
        )
        #expect(page.items.map(\.id.rawValue) == [302])
    }

    @Test func aThreePageSearchYieldsEveryMatchInOrder() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("epics/search.page-1", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try .fixture("epics/search.page-2", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-three") == true }),
            reply: try .fixture("epics/search.page-3", in: .module))

        var ids: [Int] = []
        for try await epic in testClient(transport).epics.all(matching: [.text("launch")], limit: 1) {
            ids.append(epic.id.rawValue)
        }

        #expect(ids == [301, 302, 303])
        #expect(transport.requests.count == 3)
        expectRequest(
            transport.requests[0], query: ["query": "\"launch\"", "limit": "1", "fields": everyEpicField])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": everyEpicField])
        expectRequest(
            transport.requests[2], query: ["cursor": "cursor-three", "fields": everyEpicField])
    }

    @Test func aModelOfYourOwnSelectsItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/search.page-1", in: .module))

        let page = try await testClient(transport).epics.search(
            [.not(.progress(.done))], SearchedEpic.self)

        expectRequest(transport.requests.first, query: ["query": "-is:done", "fields": "id,name"])
        #expect(page.items.first?.name == "Epic 301")
    }

    @Test func wordsAreSentUnquotedAndNegatedOneByOne() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/search.page-1", in: .module))

        _ = try await testClient(transport).epics.search(.words("Live \"Island\""), .not(.words("draft  wip")))

        expectRequest(
            transport.requests.first,
            query: ["query": "Live Island -draft -wip", "fields": everyEpicField]
        )
    }

    @Test func wordsWithNothingLeftThrowBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query[0]", reason: "free text must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).epics.search(.words(" \" "))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func theDateOperatorsRenderAsTheApiReadsThem() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/search.page-1", in: .module))

        _ = try await testClient(transport).epics.search(.created(.today), .started(.yesterday), .due(.today))

        expectRequest(
            transport.requests.first,
            query: ["query": "created:today started:yesterday due:today", "fields": everyEpicField]
        )
    }

    @Test func stateAndOverdueRenderAsTheApiReadsThem() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/search.page-1", in: .module))

        _ = try await testClient(transport).epics.search(
            .state(Epic.State.ID(500000003)), .overdue, .not(.state(Epic.State.ID(500000004))))

        expectRequest(
            transport.requests.first,
            query: ["query": "state:500000003 is:overdue -state:500000004", "fields": everyEpicField]
        )
    }

    @Test func aTeamAndAnObjectiveAreSentByTheirIdentifiers() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/search.page-1", in: .module))

        _ = try await testClient(transport).epics.search(
            .team(Team.ID(UUID(uuidString: "6B030083-691C-445E-AA39-A8E0E6C2C6F0")!)), .objective(Objective.ID(26)))

        expectRequest(
            transport.requests.first,
            query: [
                "query": "team:6b030083-691c-445e-aa39-a8e0e6c2c6f0 objective:26", "fields": everyEpicField,
            ]
        )
    }

    @Test func theFilterListsOnlyTheOperatorsAnEpicSearchAccepts() {
        #expect(
            Epic.SearchFilter.fields == [
                .id, .state, .progress, .team, .label, .objective, .owner, .requester, .title, .description,
                .comment, .has, .created, .updated, .started, .completed, .due, .archived, .overdue,
            ])
    }

    @Test func aSearchWithNoFiltersThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "a search needs at least one filter")], response: nil)
        ) {
            _ = try await testClient(transport).epics.search()
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anInvalidFilterThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query[1]", reason: "a raw filter must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).epics.search(.owner(adam), .raw(""))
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
            _ = try await testClient(transport).epics.search(.owner(adam), limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aSequenceOfAnInvalidSearchThrowsWhenReadAndSendsNothing() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            for try await _ in testClient(transport).epics.all(matching: [Epic.SearchFilter]()) {}
        }

        #expect(transport.requests.isEmpty)
    }
}

@Entity(Epic.Field.self)
private struct SearchedEpic {
    let id: Epic.ID
    let name: String
}
