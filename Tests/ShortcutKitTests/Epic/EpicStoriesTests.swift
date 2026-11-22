import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicStoriesTests {
    private let path = "/api/v4/acme/epics/101/stories"

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/stories` takes `limit`, `cursor`, `order_by`
    /// (`updated_at`, `position`, `created_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and
    /// `fields`, the same as `GET /stories`, and pages with `next_page_url`.
    /// Observed: Fixtures/stories/list.first-page.json is used as the response, written from the spec shape and not
    /// recorded.
    /// Discrepancy: not yet checked against a live response. The route has no `ids` parameter, so none is offered.
    @Test func theListIsFullByDefaultAndAsksForTheEpicsStories() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).stories.list()

        #expect(!page.items.isEmpty)
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": everyStoryField])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).stories.list(
            limit: 5, order: .descending(.position), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "position", "order_dir": "desc", "filter": "include_archived",
                "fields": everyStoryField,
            ]
        )
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).stories.list(StoryTitle.self)

        #expect(!page.items.isEmpty)
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).stories.list(after: "cursor-two")

        expectRequest(transport.requests.first, path: path, query: ["cursor": "cursor-two", "fields": everyStoryField])
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=cursor-two") == true }),
            reply: try .fixture("stories/list.next-page", in: .module))

        var ids: [Int] = []
        for try await story in testClient(transport).epics(Epic.ID(101)).stories.all(limit: 2) {
            ids.append(story.id.rawValue)
        }

        #expect(ids == [5001, 5002, 5003])
        expectRequest(transport.requests[0], path: path, query: ["limit": "2", "fields": everyStoryField])
        expectRequest(transport.requests[1], path: path, query: ["cursor": "cursor-two", "fields": everyStoryField])
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/epics/999/stories", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(Epic.ID(999)).stories.list()
        }
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).epics(Epic.ID(101)).stories.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }
}

/// A model of the tests' own: just a story's name.
@Entity(Story.Field.self)
private struct StoryTitle {
    let id: Story.ID
    let name: String
}
