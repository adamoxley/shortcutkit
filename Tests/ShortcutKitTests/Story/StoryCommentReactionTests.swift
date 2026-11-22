import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryCommentReactionTests {
    private let story = Story.ID(5001)
    private let comment = ShortcutKit.Comment.ID(6001)
    private let fullFields = "id,emoji,author,comment,created_at,uri"
    private let path = "/api/v4/acme/stories/5001/comments/6001/reactions"
    private let firstReaction = Reaction.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c01")!)

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/comments/{comment-public-id}/reactions` takes
    /// `limit`, `cursor`, `order_by` (`created_at`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of
    /// `Reaction`.
    /// Observed: Fixtures/stories/comment.reactions.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comment.reactions", in: .module))

        let page = try await testClient(transport).stories(story).comments(comment).reactions.list()

        #expect(page.items.map(\.emoji) == [":tada:", ":rocket:"])
        #expect(page.nextCursor == "reaction-cursor-two")
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comment.reactions", in: .module))

        let page = try await testClient(transport).stories(story).comments(comment).reactions.list(.full)

        #expect(page.items[0].author.name == "Ada Example")
        #expect(page.items[0].comment.id?.rawValue == 6001)
        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comment.reactions", in: .module))

        _ = try await testClient(transport).stories(story).comments(comment).reactions.list(
            limit: 5, order: .descending(.createdAt))

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_by": "created_at", "order_dir": "desc", "fields": fullFields])
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comment.reactions", in: .module))

        _ = try await testClient(transport).stories(story).comments(comment).reactions.list(
            after: "reaction-cursor-two")

        expectRequest(
            transport.requests.first, path: path, query: ["cursor": "reaction-cursor-two", "fields": fullFields])
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/comment.reactions", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=reaction-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var emoji: [String] = []
        for try await reaction in testClient(transport).stories(story).comments(comment).reactions.all(limit: 2) {
            emoji.append(reaction.emoji)
        }

        #expect(emoji == [":tada:", ":rocket:"])
        expectRequest(transport.requests[1], query: ["cursor": "reaction-cursor-two", "fields": fullFields])
    }

    /// Spec: `POST .../comments/{comment-public-id}/reactions` requires `emoji` and answers 201 with
    /// `{"entity": Reaction}`.
    /// Observed: Fixtures/stories/comment.reaction.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func reactingSendsTheEmojiAndReturnsTheReaction() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comment.reaction", in: .module, status: 201))

        let reaction = try await testClient(transport).stories(story).comments(comment).reactions.create(
            .init(emoji: ":tada:"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: path,
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"emoji":":tada:"}"#
        )
        #expect(reaction.emoji == ":tada:")
    }

    /// Spec: `DELETE .../reactions/{reaction-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response. The reaction id is sent in lower case.
    @Test func removingAReactionSendsItsIDInLowerCase() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories(story).comments(comment).reactions(firstReaction).delete()

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "\(path)/00000000-0000-4000-8000-000000000c01",
            query: [:])
    }

    @Test func removingAMissingReactionMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "DELETE",
                    path: "/api/v4/acme/stories/5001/comments/6001/reactions/00000000-0000-4000-8000-000000000c01",
                    status: 404, message: nil))
        ) {
            try await testClient(transport).stories(story).comments(comment).reactions(firstReaction).delete()
        }
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).comments(comment).reactions.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }
}
