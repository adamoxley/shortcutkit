import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ListStoriesTests {
    private let fields = "id,name,story_type,estimate"

    /// Spec: `GET /api/v4/{workspace-slug}/stories`, operation `listStories`.
    /// Observed: Fixtures/stories/list.first-page.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aFirstPageDecodesIntoFullStoriesWithTheirEmbeddedLists() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "GET"), reply: try .fixture("stories/list.first-page", in: .module))

        let page = try await testClient(transport).stories.list(.full)

        #expect(page.items.map(\.id.rawValue) == [5001, 5002])
        #expect(page.total == 3)
        #expect(page.nextCursor == "cursor-two")

        let first = try #require(page.items.first)
        #expect(first.name == "Draft the welcome email")
        #expect(first.storyType == .feature)
        #expect(first.workflowState.name == "In Progress")
        #expect(first.checklistItems.total == 3)
        #expect(first.estimate == 3)
        #expect(page.items.last?.name == "Send the welcome email")
    }

    @Test func aFirstPageSendsItsOptionsAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        _ = try await testClient(transport).stories.list(
            StoryLine.self, limit: 25, order: .descending(.position), archived: .include,
            ids: [Story.ID(5001), Story.ID(5002)])

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories",
            query: [
                "limit": "25", "order_by": "position", "order_dir": "desc", "filter": "include_archived",
                "ids": "5001,5002", "fields": fields,
            ]
        )
    }

    @Test(arguments: [
        (Story.OrderField.updatedAt, "updated_at"), (.createdAt, "created_at"), (.position, "position"),
    ])
    func eachOrderFieldIsSentUnderTheAPIsName(field: Story.OrderField, name: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        _ = try await testClient(transport).stories.list(order: .ascending(field))

        expectRequest(
            transport.requests.first,
            query: ["order_by": name, "order_dir": "asc", "fields": everyStoryField])
    }

    @Test func withNoShapeGivenAListAsksForAFullStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        let page = try await testClient(transport).stories.list()

        expectRequest(transport.requests.first, path: "/api/v4/acme/stories", query: ["fields": everyStoryField])
        #expect(page.items.first?.appURL.absoluteString == "https://app.shortcut.com/acme/story/5001")
    }

    @Test func fullAsksForEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.first-page", in: .module))

        _ = try await testClient(transport).stories.list(.full)

        expectRequest(transport.requests.first, query: ["fields": everyStoryField])
    }

    /// Spec: a request that carries a cursor may carry only `cursor` and `fields`; anything else is rejected with 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.next-page", in: .module))

        let page = try await testClient(transport).stories.list(after: "cursor-two", StoryLine.self)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories",
            query: ["cursor": "cursor-two", "fields": fields]
        )
        #expect(page.items.map(\.id.rawValue) == [5003])
        #expect(page.nextCursor == nil)
    }

    @Test(arguments: [0, -1, 101, 1000])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anEmptyListOfIDsIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "ids", reason: "must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).stories.list(ids: [])
        }

        #expect(transport.requests.isEmpty)
    }

    /// A story with no `id` cannot be told apart from the others, so the page fails and the story is never skipped.
    @Test func aStoryWithoutAnIdFailsThePageAndIsNotSkipped() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.missing-id", in: .module))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories.list(StoryName.self)
        }

        guard case .decoding(let location)? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }

        #expect(location.contains("id"))
    }

    @Test func aNotFoundMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories.list()
        }
    }

    @Test func anUnprocessableRequestMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "GET", path: "/api/v4/acme/stories", status: 422, message: nil))
        ) {
            _ = try await testClient(transport).stories.list()
        }
    }
}

@Entity(Story.Field.self)
private struct StoryLine {
    let id: Story.ID
    let name: String
    let storyType: Story.Kind
    let estimate: Int?
}

@Entity(Story.Field.self)
private struct StoryName {
    let id: Story.ID
    let name: String
}
