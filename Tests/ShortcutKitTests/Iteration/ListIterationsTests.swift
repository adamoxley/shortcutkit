import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ListIterationsTests {
    /// Spec: `GET /api/v4/{workspace-slug}/iterations`, operation `listIterations`, takes `limit`, `cursor`,
    /// `order_by` (`updated_at` or `start_date`), `order_dir`, `filter` (`all`) and `fields`.
    /// Observed: Fixtures/iterations/list.first-page and list.next-page, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aFirstPageDecodesIntoFullIterations() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "GET"), reply: try .fixture("iterations/list.first-page", in: .module))

        let page = try await testClient(transport).iterations.list(.full)

        #expect(page.items.map(\.id.rawValue) == [701, 702])
        #expect(page.total == 3)
        #expect(page.nextCursor == "cursor-two")
        #expect(page.items.first?.description == "Two weeks of onboarding work.")
        #expect(page.items.last?.description == nil)
    }

    @Test func aFirstPageSendsItsOptionsAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/list.first-page", in: .module))

        _ = try await testClient(transport).iterations.list(
            .full, limit: 25, order: .descending(.startDate), filter: .all)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/iterations",
            query: [
                "limit": "25", "order_by": "start_date", "order_dir": "desc", "filter": "all",
                "fields": everyIterationField,
            ]
        )
    }

    @Test(arguments: [(Iteration.OrderField.updatedAt, "updated_at"), (.startDate, "start_date")])
    func eachOrderFieldIsSentUnderTheAPIsName(field: Iteration.OrderField, name: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/list.first-page", in: .module))

        _ = try await testClient(transport).iterations.list(order: .ascending(field))

        expectRequest(
            transport.requests.first, query: ["order_by": name, "order_dir": "asc", "fields": everyIterationField])
    }

    @Test func aNextPageCarriesOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/list.next-page", in: .module))

        let page = try await testClient(transport).iterations.list(after: "cursor-two")

        expectRequest(transport.requests.first, query: ["cursor": "cursor-two", "fields": everyIterationField])
        #expect(page.items.map(\.id.rawValue) == [703])
        #expect(page.nextCursor == nil)
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideTheRangeThrowsBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).iterations.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func everyPageIsWalkedAndTheOptionsGoOnTheFirstRequestOnly() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("iterations/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try .fixture("iterations/list.next-page", in: .module))

        var ids: [Int] = []
        for try await iteration in testClient(transport).iterations.all(limit: 2, order: .ascending(.startDate)) {
            ids.append(iteration.id.rawValue)
        }

        #expect(ids == [701, 702, 703])
        expectRequest(
            transport.requests[0],
            query: ["limit": "2", "order_by": "start_date", "order_dir": "asc", "fields": everyIterationField])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": everyIterationField])
    }

    @Test func aLimitOutsideTheRangeMakesTheSequenceThrowBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            for try await _ in testClient(transport).iterations.all(limit: 0) {}
        }

        #expect(transport.requests.isEmpty)
    }
}
