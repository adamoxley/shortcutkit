import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct AllStoriesTests {
    /// Spec: `GET /api/v4/{workspace-slug}/stories` pages with `next_page_url`, which carries the cursor.
    /// Observed: Fixtures/stories/list.first-page and list.next-page, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aTwoPageListYieldsEveryStoryInOrder() async throws {
        let transport = twoPageTransport()

        var ids: [Int] = []
        for try await story in testClient(transport).stories.all() {
            ids.append(story.id.rawValue)
        }

        #expect(ids == [5001, 5002, 5003])
        #expect(transport.requests.count == 2)
        expectRequest(transport.requests[0], path: "/api/v4/acme/stories", query: ["fields": everyStoryField])
        expectRequest(
            transport.requests[1], path: "/api/v4/acme/stories",
            query: ["cursor": "cursor-two", "fields": everyStoryField])
    }

    @Test func theOptionsGoOnTheFirstRequestOnlyAndTheLaterPagesCarryOnlyACursor() async throws {
        let transport = twoPageTransport()

        let stories = testClient(transport).stories.all(
            limit: 2, order: .descending(.createdAt), archived: .include, ids: [Story.ID(5001)])
        for try await _ in stories {}

        expectRequest(
            transport.requests[0],
            query: [
                "limit": "2", "order_by": "created_at", "order_dir": "desc", "filter": "include_archived",
                "ids": "5001", "fields": everyStoryField,
            ]
        )
        expectRequest(transport.requests[1], query: ["cursor": "cursor-two", "fields": everyStoryField])
    }

    @Test func stoppingEarlyFetchesNoMorePagesThanWereNeeded() async throws {
        let transport = twoPageTransport()

        for try await _ in testClient(transport).stories.all() {
            break
        }

        #expect(transport.requests.count == 1)
    }

    @Test func aLimitOutsideTheRangeMakesTheSequenceThrowBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            for try await _ in testClient(transport).stories.all(limit: 0) {}
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aFailureOnTheSecondPageThrowsAndNoThirdRequestIsSent() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: .json(#"{"message":"down"}"#, status: 500))

        var ids: [Int] = []

        await #expect(
            throws: ShortcutError.server(
                .init(method: "GET", path: "/api/v4/acme/stories", status: 500, message: "down"))
        ) {
            for try await story in testClient(transport).stories.all() {
                ids.append(story.id.rawValue)
            }
        }

        #expect(ids == [5001, 5002])
        #expect(transport.requests.count == 2)
    }

    private func twoPageTransport() -> MockTransport {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try! .fixture("stories/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try! .fixture("stories/list.next-page", in: .module))
        return transport
    }
}
