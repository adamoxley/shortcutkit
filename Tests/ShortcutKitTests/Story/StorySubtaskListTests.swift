import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StorySubtaskListTests {
    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/sub-task-stories` takes `limit`, `cursor`,
    /// `order_by` (`updated_at`, `position`, `created_at`), `order_dir`, `filter` (`exclude_archived`,
    /// `include_archived`) and `fields`, and answers a page of `Story`.
    /// Observed: Fixtures/stories/sub-task-stories.first-page.json, recorded from the sandbox. Archived sub-tasks are
    /// left out by default and come back with `include_archived`, `filter=all` is 400, and a story with no sub-tasks
    /// answers an empty page.
    /// Discrepancy: none.
    @Test func aStorysSubtasksAreFullStoriesListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/sub-task-stories.first-page", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).subtasks.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories/701/sub-task-stories",
            query: ["fields": everyStoryField]
        )
        #expect(page.items.map(\.id.rawValue) == [18, 19])
        #expect(page.items.map { $0.parentStory?.id.rawValue } == [17, 17])
        #expect(page.nextCursor == "subtasks-two")
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/sub-task-stories.first-page", in: .module))

        _ = try await testClient(transport).stories(Story.ID(701)).subtasks.list(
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

        let page = try await testClient(transport).stories(Story.ID(701)).subtasks.list(after: "subtasks-two")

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
        for try await story in testClient(transport).stories(Story.ID(701)).subtasks.all(limit: 2) {
            ids.append(story.id.rawValue)
        }

        #expect(ids == [18, 19, 20, 21])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": everyStoryField])
        expectRequest(transport.requests[1], query: ["cursor": "subtasks-two", "fields": everyStoryField])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/sub-task-stories.second-page", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).subtasks.list(SubtaskName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["Customize for your Team", "Share Progress with the Roadmap"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(Story.ID(701)).subtasks.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories/999/sub-task-stories", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).subtasks.list()
        }
    }
}

/// A model of the tests' own: just a story's name.
@Entity(Story.Field.self)
private struct SubtaskName {
    let id: Story.ID
    let name: String
}
