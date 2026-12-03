import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct LabelStoriesTests {
    private let label = Label.ID(72)
    private let path = "/api/v4/acme/labels/72/stories"

    /// Spec: `GET /api/v4/{workspace-slug}/labels/{label-public-id}/stories` takes `limit`, `cursor`, `order_by`
    /// (`updated_at`, `position`, `created_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and
    /// `fields`, and answers a page of `Story`.
    /// Observed: Fixtures/labels/stories.list.json, redacted from a live response. The page holds the stories that have
    /// the label, `total_items` counts them, and archived ones are left out unless `filter=include_archived` is sent.
    /// A limit of 0 or 101 answers 400, and a cursor with any other parameter but `fields` answers 422.
    /// Discrepancy: none. Validated against the live API.
    @Test func theListIsFullByDefaultAndAsksForTheLabelsStories() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/stories.list", in: .module))

        let page = try await testClient(transport).labels(label).stories.list()

        #expect(page.items.map(\.id.rawValue) == [107, 100])
        #expect(page.items.map(\.name) == ["Draft the welcome email", "Write the runbook"])
        #expect(page.total == 10)
        #expect(page.nextCursor == "label-stories-two")
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": everyStoryField])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/stories.list", in: .module))

        _ = try await testClient(transport).labels(label).stories.list(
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
        transport.script(.init(), reply: try .fixture("labels/stories.list", in: .module))

        let page = try await testClient(transport).labels(label).stories.list(LabelStoryName.self)

        #expect(page.items.map(\.name) == ["Draft the welcome email", "Write the runbook"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/stories.list.next-page", in: .module))

        let page = try await testClient(transport).labels(label).stories.list(after: "label-stories-two")

        #expect(page.items.map(\.id.rawValue) == [151, 143])
        #expect(page.nextCursor == nil)
        expectRequest(
            transport.requests.first, path: path, query: ["cursor": "label-stories-two", "fields": everyStoryField])
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("labels/stories.list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=label-stories-two") == true }),
            reply: try .fixture("labels/stories.list.next-page", in: .module))

        var ids: [Int] = []
        for try await story in testClient(transport).labels(label).stories.all(limit: 2) {
            ids.append(story.id.rawValue)
        }

        #expect(ids == [107, 100, 151, 143])
        expectRequest(transport.requests[0], path: path, query: ["limit": "2", "fields": everyStoryField])
        expectRequest(
            transport.requests[1], path: path, query: ["cursor": "label-stories-two", "fields": everyStoryField])
    }

    @Test func aMissingLabelMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/labels/999/stories", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).labels(Label.ID(999)).stories.list()
        }
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).labels(label).stories.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }
}

/// A model of the tests' own: just a story's name.
@Entity(Story.Field.self)
private struct LabelStoryName {
    let id: Story.ID
    let name: String
}
