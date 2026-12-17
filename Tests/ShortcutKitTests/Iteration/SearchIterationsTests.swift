import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SearchIterationsTests {
    /// Spec: `GET /api/v4/{workspace-slug}/iterations/search`, operation `searchIterations`, which pages with `next_page_url`
    /// and takes `query`, `limit`, `cursor` and `fields`.
    /// Observed: Fixtures/iterations/search.page-1, -2 and -3, written from the spec shape and not recorded.
    /// Discrepancy: the API does not search `start_date` or `end_date`. Every other operator was validated against the live
    /// API.
    @Test func aFirstPageSendsTheQueryTheLimitAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/search.page-1", in: .module))

        let page = try await testClient(transport).iterations.search(.text("sprint"), .not(.text("draft")), limit: 25)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/iterations/search",
            query: ["query": "\"sprint\" -\"draft\"", "limit": "25", "fields": everyIterationField]
        )
        #expect(page.items.map(\.id.rawValue) == [801])
        #expect(page.nextCursor == "cursor-two")
    }

    @Test func aNextPageCarriesOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/search.page-2", in: .module))

        let page = try await testClient(transport).iterations.search(after: "cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/iterations/search",
            query: ["cursor": "cursor-two", "fields": everyIterationField]
        )
        #expect(page.items.map(\.id.rawValue) == [802])
    }

    @Test func aThreePageSearchYieldsEveryMatchInOrder() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("iterations/search.page-1", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try .fixture("iterations/search.page-2", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-three") == true }),
            reply: try .fixture("iterations/search.page-3", in: .module))

        var ids: [Int] = []
        for try await iteration in testClient(transport).iterations.all(matching: [.text("launch")], limit: 1) {
            ids.append(iteration.id.rawValue)
        }

        #expect(ids == [801, 802, 803])
        #expect(transport.requests.count == 3)
        expectRequest(
            transport.requests[0], query: ["query": "\"launch\"", "limit": "1", "fields": everyIterationField])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": everyIterationField])
        expectRequest(transport.requests[2], query: ["cursor": "cursor-three", "fields": everyIterationField])
    }

    @Test func aModelOfYourOwnSelectsItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/search.page-1", in: .module))

        let page = try await testClient(transport).iterations.search([.not(.raw("has:team"))], SearchedIteration.self)

        expectRequest(transport.requests.first, query: ["query": "-has:team", "fields": "id,name"])
        #expect(page.items.first?.name == "Iteration 801")
    }

    @Test func theFilterListsOnlyTheOperatorsAnEpicSearchAccepts() {
        #expect(Iteration.SearchFilter.fields == [.id, .team, .has, .title, .created, .updated])
    }

    @Test func aSearchWithNoFiltersThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "a search needs at least one filter")], response: nil)
        ) {
            _ = try await testClient(transport).iterations.search()
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anInvalidFilterThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query[1]", reason: "a raw filter must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).iterations.search(.text("sprint"), .raw(""))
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
            _ = try await testClient(transport).iterations.search(.text("sprint"), limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aSequenceOfAnInvalidSearchThrowsWhenReadAndSendsNothing() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            for try await _ in testClient(transport).iterations.all(matching: [Iteration.SearchFilter]()) {}
        }

        #expect(transport.requests.isEmpty)
    }
}

@Entity(Iteration.Field.self)
private struct SearchedIteration {
    let id: Iteration.ID
    let name: String
}
