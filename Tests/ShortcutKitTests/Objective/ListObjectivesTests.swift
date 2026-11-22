import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ListObjectivesTests {
    /// Spec: `GET /api/v4/{workspace-slug}/objectives`, operation `listObjectives`, takes `limit`, `cursor`,
    /// `order_by` (`updated_at`), `order_dir`, `filter` (`exclude_archived` or `include_archived`) and `fields`.
    /// Observed: Fixtures/objectives/list.first-page and list.next-page, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aFirstPageDecodesIntoFullObjectives() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "GET"), reply: try .fixture("objectives/list.first-page", in: .module))

        let page = try await testClient(transport).objectives.list(.full)

        #expect(page.items.map(\.id.rawValue) == [901, 902])
        #expect(page.total == 3)
        #expect(page.nextCursor == "cursor-two")
        #expect(page.items.last?.state == .done)
        #expect(page.items.last?.completed == true)
        #expect(page.items.last?.completedAt != nil)
    }

    @Test func aFirstPageSendsItsOptionsAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/list.first-page", in: .module))

        _ = try await testClient(transport).objectives.list(
            .full, limit: 25, order: .ascending(.updatedAt), archived: .include)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/objectives",
            query: [
                "limit": "25", "order_by": "updated_at", "order_dir": "asc", "filter": "include_archived",
                "fields": everyObjectiveField,
            ]
        )
    }

    @Test func aNextPageCarriesOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/list.next-page", in: .module))

        let page = try await testClient(transport).objectives.list(after: "cursor-two")

        expectRequest(transport.requests.first, query: ["cursor": "cursor-two", "fields": everyObjectiveField])
        #expect(page.items.map(\.id.rawValue) == [903])
        #expect(page.nextCursor == nil)
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideTheRangeThrowsBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func everyPageIsWalkedAndTheOptionsGoOnTheFirstRequestOnly() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("objectives/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try .fixture("objectives/list.next-page", in: .module))

        var ids: [Int] = []
        for try await objective in testClient(transport).objectives.all(limit: 2, archived: .exclude) {
            ids.append(objective.id.rawValue)
        }

        #expect(ids == [901, 902, 903])
        expectRequest(
            transport.requests[0],
            query: ["limit": "2", "filter": "exclude_archived", "fields": everyObjectiveField])
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": everyObjectiveField])
    }
}
