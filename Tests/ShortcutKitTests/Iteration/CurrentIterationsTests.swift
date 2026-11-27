import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CurrentIterationsTests {
    /// Spec: `GET /api/v4/{workspace-slug}/iterations`, operation `listIterations`, takes `limit`, `cursor`,
    /// `order_by` (`updated_at` or `start_date`), `order_dir`, `filter` (`all`) and `fields`.
    /// Observed: Fixtures/iterations/list.first-page and list.next-page, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    /// Spec: `GET /api/v4/{workspace-slug}/iterations/current` takes `limit`, `cursor`, `order_by` (`updated_at`,
    /// `start_date`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `Iteration`: the started
    /// iterations of the teams the signed-in member belongs to.
    /// Observed: the live API answers each option above and 400 for any other. When no iteration is current it answers
    /// HTTP 404, not an empty page, with `{"error": "No started iteration found for user's teams", "message": "The
    /// authenticated user is not associated with any teams that have a currently started iteration."}`.
    /// Discrepancy: the spec does not say that an empty result is a 404. Fixtures/iterations/list.first-page.json is
    /// used as the response, because no workspace to hand has a current iteration.
    @Test func aFirstPageDecodesIntoFullIterations() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "GET"), reply: try .fixture("iterations/list.first-page", in: .module))

        let page = try await testClient(transport).iterations.current.list(.full)

        #expect(page.items.map(\.id.rawValue) == [701, 702])
        #expect(page.total == 3)
        #expect(page.nextCursor == "cursor-two")
        #expect(page.items.first?.description == "Two weeks of onboarding work.")
        #expect(page.items.last?.description == nil)
    }

    @Test func aFirstPageSendsItsOptionsAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/list.first-page", in: .module))

        _ = try await testClient(transport).iterations.current.list(
            .full, limit: 25, order: .descending(.startDate), filter: .all)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/iterations/current",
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

        _ = try await testClient(transport).iterations.current.list(order: .ascending(field))

        expectRequest(
            transport.requests.first, query: ["order_by": name, "order_dir": "asc", "fields": everyIterationField])
    }

    @Test func aNextPageCarriesOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/list.next-page", in: .module))

        let page = try await testClient(transport).iterations.current.list(after: "cursor-two")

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
            _ = try await testClient(transport).iterations.current.list(limit: limit)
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
        let current = testClient(transport).iterations.current

        for try await iteration in current.all(limit: 2, order: .ascending(.startDate)) {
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
            for try await _ in testClient(transport).iterations.current.all(limit: 0) {}
        }

        #expect(transport.requests.isEmpty)
    }

    private static let noCurrentIteration =
        #"""
        {"error":"No started iteration found for user's teams",
        "message":"The authenticated user is not associated with any teams that have a currently started iteration."}
        """#

    @Test func whenNoIterationIsCurrentTheAPIsNotFoundIsThrownWithItsMessage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                Self.noCurrentIteration,
                status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/iterations/current", status: 404,
                    message:
                        "The authenticated user is not associated with any teams that have a currently started iteration."
                ))
        ) {
            _ = try await testClient(transport).iterations.current.list()
        }
    }
}
