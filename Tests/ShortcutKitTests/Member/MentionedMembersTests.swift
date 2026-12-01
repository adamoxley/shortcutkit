import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct MentionedMembersTests {
    private static let comment = Comment.ID(7)

    // MARK: - The eight routes

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/mentioned-members` takes `limit`, `cursor`,
    /// `order_by` (`name`), `order_dir`, `filter` (`exclude_disabled`, `include_disabled`) and `fields`, and answers a
    /// page of `Member`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded. The live API
    /// answers 200 with an empty list when nothing is mentioned.
    /// Discrepancy: not yet checked against a live response with items.
    @Test func anEpicsMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).mentionedMembers.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epics/101/mentioned-members",
            query: ["fields": everyMemberField])
        #expect(page.items.map(\.name) == ["Ada Example", "Grace Example"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/{comment-public-id}/mentioned-members`
    /// takes the same parameters and answers a page of `Member`.
    /// Observed: Fixtures/members/mentioned.epic-comment.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func anEpicCommentsMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/mentioned.epic-comment", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).comments(Self.comment).mentionedMembers.list()

        expectRequest(
            transport.requests.first, method: "GET",
            path: "/api/v4/acme/epics/101/comments/7/mentioned-members", query: ["fields": everyMemberField])
        #expect(page.items.map(\.name) == ["Ada Example"])
        #expect(page.items.first?.teams.items.map(\.name) == ["Example Team"])
        #expect(page.nextCursor == nil)
    }

    /// Spec: `GET /api/v4/{workspace-slug}/files/{file-public-id}/mentioned-members` takes the same parameters and
    /// answers a page of `Member`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded. The live API
    /// answers 200 with an empty list when nothing is mentioned.
    /// Discrepancy: not yet checked against a live response with items.
    @Test func aFilesMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        _ = try await testClient(transport).files(File.ID(31)).mentionedMembers.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/files/31/mentioned-members",
            query: ["fields": everyMemberField])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/iterations/{iteration-public-id}/mentioned-members` takes the same
    /// parameters and answers a page of `Member`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded. The live API
    /// answers 200 with an empty list when nothing is mentioned.
    /// Discrepancy: not yet checked against a live response with items.
    @Test func anIterationsMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        _ = try await testClient(transport).iterations(Iteration.ID(41)).mentionedMembers.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/iterations/41/mentioned-members",
            query: ["fields": everyMemberField])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/linked-files/{linked-file-public-id}/mentioned-members` takes the same
    /// parameters and answers a page of `Member`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aLinkedFilesMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        _ = try await testClient(transport).linkedFiles(LinkedFile.ID(51)).mentionedMembers.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/linked-files/51/mentioned-members",
            query: ["fields": everyMemberField])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/mentioned-members` takes the same parameters and
    /// answers a page of `Member`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded. The live API
    /// answers 200 with an empty list when nothing is mentioned.
    /// Discrepancy: not yet checked against a live response with items.
    @Test func aStorysMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        _ = try await testClient(transport).stories(Story.ID(61)).mentionedMembers.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/stories/61/mentioned-members",
            query: ["fields": everyMemberField])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/comments/{comment-public-id}/mentioned-members`
    /// takes the same parameters and answers a page of `Member`.
    /// Observed: Fixtures/members/mentioned.story-comment.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func aStoryCommentsMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/mentioned.story-comment", in: .module))

        let page = try await testClient(transport).stories(Story.ID(61)).comments(Self.comment).mentionedMembers
            .list()

        expectRequest(
            transport.requests.first, method: "GET",
            path: "/api/v4/acme/stories/61/comments/7/mentioned-members", query: ["fields": everyMemberField])
        #expect(page.items.map(\.name) == ["Ada Example"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/checklist-items/{checklist-item-public-id}/mentioned-members`
    /// takes the same parameters and answers a page of `Member`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded. The live API
    /// answers 200 with an empty list when nothing is mentioned.
    /// Discrepancy: not yet checked against a live response with items.
    @Test func aChecklistItemsMentionedMembersAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        _ = try await testClient(transport).stories(Story.ID(61)).checklistItems(ChecklistItem.ID(71))
            .mentionedMembers.list()

        expectRequest(
            transport.requests.first, method: "GET",
            path: "/api/v4/acme/stories/61/checklist-items/71/mentioned-members",
            query: ["fields": everyMemberField])
    }

    // MARK: - Options, paging and errors

    /// Observed against the live API: `limit` of 0 or 101 is 400, an unknown `filter` or `fields` value is 400, a cursor
    /// that was not issued is 422 "Invalid cursor", a cursor sent with any other parameter is 422, and an unknown
    /// parent is 404.
    /// Discrepancy: none. Validated against the live API.
    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.second-page", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).mentionedMembers.list(
            limit: 5, order: .ascending(.name), disabled: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_disabled",
                "fields": everyMemberField,
            ]
        )
    }

    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.second-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).mentionedMembers.list(after: "mentioned-two")

        expectRequest(transport.requests.first, query: ["cursor": "mentioned-two", "fields": everyMemberField])
        #expect(page.items.map(\.name) == ["Katherine Example"])
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("members/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-two") == true }),
            reply: try .fixture("members/list.second-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-three") == true }),
            reply: try .fixture("members/list.third-page", in: .module))

        var names: [String] = []
        for try await member in testClient(transport).epics(Epic.ID(101)).mentionedMembers.all(limit: 2) {
            names.append(member.name)
        }

        #expect(names.first == "Ada Example")
        #expect(names.count >= 3)
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": everyMemberField])
        expectRequest(transport.requests[1], query: ["cursor": "members-two", "fields": everyMemberField])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.second-page", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).mentionedMembers.list(MentionedName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["Katherine Example"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).epics(Epic.ID(101)).mentionedMembers.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingParentMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/epics/999/mentioned-members", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(Epic.ID(999)).mentionedMembers.list()
        }
    }
}

/// A model of the tests' own: just a member's name.
@Entity(Member.Field.self)
private struct MentionedName {
    let id: Member.ID
    let name: String
}
