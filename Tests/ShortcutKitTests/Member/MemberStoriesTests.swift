import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct MemberStoriesTests {
    private static let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000000a1")!)
    private static let path = "/api/v4/acme/members/00000000-0000-4000-8000-0000000000a1/stories"

    /// Spec: `GET /api/v4/{workspace-slug}/members/{member-public-id}/stories` takes `limit`, `cursor`, `order_by`
    /// (`updated_at`, `position`, `created_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and
    /// `fields`, and answers a page of `Story`.
    /// Observed: Fixtures/stories/list.of-member.json, recorded from a live response, then redacted. The route answers
    /// exactly the stories the member owns, and leaves out one the member only requested or follows. An unknown member
    /// is 404, `limit` of 0 is 400, an `order_by` of `name` is 400, and a cursor sent with another parameter is 422.
    /// Discrepancy: none. Validated against the live API.
    @Test func aMembersStoriesAreFullStoriesListedUnderThem() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.of-member", in: .module))

        let page = try await testClient(transport).members(Self.member).stories.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: Self.path,
            query: ["fields": everyStoryField]
        )
        #expect(page.items.map(\.id.rawValue) == [17, 196])
        #expect(page.items.map(\.name) == ["Get Started with Shortcut", "Write the docs"])
        #expect(page.total == 44)
        #expect(page.nextCursor == "member-stories-two")
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.of-member", in: .module))

        _ = try await testClient(transport).members(Self.member).stories.list(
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
        transport.script(.init(), reply: try .fixture("stories/list.of-member", in: .module))

        _ = try await testClient(transport).members(Self.member).stories.list(after: "member-stories-two")

        expectRequest(transport.requests.first, query: ["cursor": "member-stories-two", "fields": everyStoryField])
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/list.of-member", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=member-stories-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":44,"total_pages":2,"entities":[]}"#))

        var ids: [Int] = []
        for try await story in testClient(transport).members(Self.member).stories.all(limit: 2) {
            ids.append(story.id.rawValue)
        }

        #expect(ids == [17, 196])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": everyStoryField])
        expectRequest(transport.requests[1], query: ["cursor": "member-stories-two", "fields": everyStoryField])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/list.of-member", in: .module))

        _ = try await testClient(transport).members(Self.member).stories.list(MemberStoryName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).members(Self.member).stories.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingMemberMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(.init(method: "GET", path: Self.path, status: 404, message: nil))
        ) {
            _ = try await testClient(transport).members(Self.member).stories.list()
        }
    }
}

/// A model of the tests' own: just a story's name.
@Entity(Story.Field.self)
private struct MemberStoryName {
    let id: Story.ID
    let name: String
}
