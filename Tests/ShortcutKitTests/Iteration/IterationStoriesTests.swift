import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct IterationStoriesTests {
    /// Spec: `GET /api/v4/{workspace-slug}/iterations/{iteration-public-id}/stories` takes `limit`, `cursor`, `order_by`
    /// (`updated_at`, `position`, `created_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and
    /// `fields`, and answers a page of `Story`.
    /// Observed: the live API answers each of those options with the values above and 400 for any other, and 404 for
    /// an iteration that does not exist. Fixtures/stories/sub-task-stories.first-page.json is a recorded page of stories
    /// and is used as the response, since it is the same `Story`. No iteration with stories has been read live, because
    /// the workspaces to hand have none.
    /// Discrepancy: none known.
    @Test func anIterationsStoriesAreFullStoriesListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/sub-task-stories.first-page", in: .module))

        let page = try await testClient(transport).iterations(Iteration.ID(51)).stories.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/iterations/51/stories",
            query: ["fields": everyStoryField]
        )
        #expect(page.items.map(\.id.rawValue) == [18, 19])
        #expect(page.nextCursor == "subtasks-two")
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/sub-task-stories.first-page", in: .module))

        _ = try await testClient(transport).iterations(Iteration.ID(51)).stories.list(
            limit: 5, order: .descending(.position), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "position", "order_dir": "desc", "filter": "include_archived",
                "fields": everyStoryField,
            ]
        )
    }

    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/sub-task-stories.second-page", in: .module))

        let page = try await testClient(transport).iterations(Iteration.ID(51)).stories.list(after: "subtasks-two")

        expectRequest(transport.requests.first, query: ["cursor": "subtasks-two", "fields": everyStoryField])
        #expect(page.items.map(\.id.rawValue) == [20, 21])
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/sub-task-stories.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=subtasks-two") == true }),
            reply: try .fixture("stories/sub-task-stories.second-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=subtasks-three") == true }),
            reply: .json(#"{"current_items":0,"current_page":3,"total_items":4,"total_pages":2,"entities":[]}"#))

        var ids: [Int] = []
        for try await story in testClient(transport).iterations(Iteration.ID(51)).stories.all(limit: 2) {
            ids.append(story.id.rawValue)
        }

        #expect(ids == [18, 19, 20, 21])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": everyStoryField])
        expectRequest(transport.requests[1], query: ["cursor": "subtasks-two", "fields": everyStoryField])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/sub-task-stories.second-page", in: .module))

        let page = try await testClient(transport).iterations(Iteration.ID(51)).stories.list(IterationStoryName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["Customize for your Team", "Share Progress with the Roadmap"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).iterations(Iteration.ID(51)).stories.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/iterations/999/stories", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).iterations(Iteration.ID(999)).stories.list()
        }
    }
}

/// A model of the tests' own: just a story's name.
@Entity(Story.Field.self)
private struct IterationStoryName {
    let id: Story.ID
    let name: String
}
