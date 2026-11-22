import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct AllEpicsTests {
    private let fields =
        "id,name,description,epic_state,healths,stories,owners,followers,comments,objectives,updated_at,completed_at"

    /// Spec: `GET /api/v4/{workspace-slug}/epics` pages with `next_page_url`, which carries the cursor.
    /// Observed: Fixtures/epics/list.first-page, all.second-page and all.third-page, written from the spec shape and
    /// not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aThreePageListYieldsEveryEpicInOrder() async throws {
        let transport = threePageTransport()

        var ids: [Int] = []
        for try await epic in testClient(transport).epics.all(EpicSummary.self) {
            ids.append(epic.id.rawValue)
        }

        #expect(ids == [101, 102, 103, 104])
        #expect(transport.requests.count == 3)
        expectRequest(transport.requests[0], path: "/api/v4/acme/epics", query: ["fields": fields])
        expectRequest(
            transport.requests[1], path: "/api/v4/acme/epics", query: ["cursor": "cursor-two", "fields": fields])
        expectRequest(
            transport.requests[2], path: "/api/v4/acme/epics", query: ["cursor": "cursor-three", "fields": fields])
    }

    @Test func theOptionsGoOnTheFirstRequestOnlyAndTheLaterPagesCarryOnlyACursor() async throws {
        let transport = threePageTransport()

        let epics = testClient(transport).epics.all(
            EpicSummary.self, limit: 2, order: .descending(.updatedAt), archived: .include)
        for try await _ in epics {}

        expectRequest(
            transport.requests[0],
            query: [
                "limit": "2", "order_by": "updated_at", "order_dir": "desc", "filter": "include_archived",
                "fields": fields,
            ]
        )
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": fields])
        expectRequest(transport.requests[2], query: ["cursor": "cursor-three", "fields": fields])
    }

    @Test func aFailureOnTheSecondPageThrowsAndNoThirdRequestIsSent() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("epics/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: .json(#"{"message":"down"}"#, status: 500))

        var ids: [Int] = []

        await #expect(
            throws: ShortcutError.server(.init(method: "GET", path: "/api/v4/acme/epics", status: 500, message: "down"))
        ) {
            for try await epic in testClient(transport).epics.all(EpicSummary.self) {
                ids.append(epic.id.rawValue)
            }
        }

        #expect(ids == [101, 102])
        #expect(transport.requests.count == 2)
    }

    @Test func cancellingMidIterationStopsFurtherRequests() async throws {
        let transport = threePageTransport()
        let epics = testClient(transport).epics

        let task = Task {
            var count = 0

            for try await _ in epics.all(EpicSummary.self) {
                count += 1

                if count == 2 {
                    withUnsafeCurrentTask { $0?.cancel() }
                }
            }

            return count
        }

        await #expect(throws: CancellationError.self) {
            _ = try await task.value
        }

        #expect(transport.requests.count == 1)
    }

    @Test func stoppingEarlyFetchesNoMorePagesThanWereNeeded() async throws {
        let transport = threePageTransport()

        for try await epic in testClient(transport).epics.all(EpicSummary.self) where epic.id.rawValue == 102 {
            break
        }

        #expect(transport.requests.count == 1)
    }

    @Test func aLimitOutsideOneToAHundredThrowsWhenReadAndSendsNothing() async throws {
        let transport = threePageTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                response: nil
            )
        ) {
            for try await _ in testClient(transport).epics.all(EpicSummary.self, limit: 101) {}
        }

        #expect(transport.requests.isEmpty)
    }

    private func threePageTransport() -> MockTransport {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try! .fixture("epics/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try! .fixture("epics/all.second-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-three") == true }),
            reply: try! .fixture("epics/all.third-page", in: .module))
        return transport
    }
}
