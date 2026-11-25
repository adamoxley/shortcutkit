import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicCommentDeletedTests {
    private let epic = Epic.ID(101)

    /// Observed: Fixtures/epics/comments.deleted-parent.json, recorded from a live epic and renamed. A deleted
    /// top-level comment arrives with `id`, `text`, `uri` and `app_url` null, and its replies still listed.
    /// Discrepancy: the spec requires those four fields on `ThreadedCommentSlim`, and the API sends null.
    @Test func aDeletedCommentTakesItsIdentifierFromItsAddresses() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.deleted-parent", in: .module))

        let page = try await testClient(transport).epics(epic).comments.list()

        let comment = try #require(page.items.first)
        #expect(comment.deleted)
        #expect(comment.id.rawValue == 999)
        #expect(comment.text == nil)
        #expect(comment.uri == nil)
        #expect(comment.parentID == nil)
        #expect(comment.comments.items.map(\.id?.rawValue) == [1380])
    }

    /// Observed: Fixtures/epics/comments.replies-of-deleted-parent.json. A reply to a deleted comment carries a
    /// `parent_comment` with a null `id`, and a deleted reply has no `uri`.
    @Test func aReplyToADeletedCommentKnowsItsParent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.replies-of-deleted-parent", in: .module))

        let page = try await testClient(transport).epics(epic).comments(Comment.ID(999)).replies.list()

        let deletedReply = page.items[0]
        let reply = page.items[1]
        #expect(deletedReply.deleted)
        #expect(deletedReply.id.rawValue == 1381)
        #expect(deletedReply.parentID?.rawValue == 999)
        #expect(reply.id.rawValue == 1380)
        #expect(reply.parentComment?.deleted == true)
        #expect(reply.parentComment?.id == nil)
        #expect(reply.parentID?.rawValue == 999)
    }
}
