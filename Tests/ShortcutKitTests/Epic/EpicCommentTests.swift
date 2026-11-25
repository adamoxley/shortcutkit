import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicCommentTests {
    private let epic = Epic.ID(101)
    private let fullFields =
        "id,text,deleted,author,created_at,updated_at,parent_comment,comments,epic,app_url,uri,external_id,"
        + "mentioned_members,mentioned_teams"
    private let path = "/api/v4/acme/epics/101/comments"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/comments` takes `limit`, `cursor`, `order_by`
    /// (`updated_at`, `created_at`), `order_dir`, `filter` (`all`), `ids` and `fields`, and answers a page of
    /// `ThreadedComment`. `id`, `text`, `app_url`, `uri` and `parent_comment` are nullable.
    /// Observed: Fixtures/epics/comments.list.json, written from the spec shape and not recorded. Its second comment is
    /// deleted, which is how the spec's null `id` and `text` arrive.
    /// Discrepancy: not yet checked against a live response.
    @Test func withNoShapeGivenTheListIsFullAndACommentCanBeDeleted() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.list", in: .module))

        let page = try await testClient(transport).epics(epic).comments.list()

        #expect(page.items.count == 2)
        #expect(page.total == 3)
        #expect(page.nextCursor == "comment-cursor-two")
        #expect(page.items[0].id.rawValue == 7001)
        #expect(page.items[0].text == "Ready for review.")
        #expect(page.items[0].author.name == "Ada Example")
        #expect(page.items[0].parentComment == nil)
        #expect(page.items[1].deleted)
        #expect(page.items[1].id.rawValue == 7003)
        #expect(page.items[1].text == nil)
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndAsksForAllOfThem() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.list", in: .module))

        let page = try await testClient(transport).epics(epic).comments.list(.full)

        #expect(page.items[0].comments.items.map(\.text) == ["Agreed."])
        #expect(page.items[0].epic.name == "Launch the new onboarding")
        #expect(page.items[0].externalID == nil)
        #expect(page.items[0].mentionedMembers.items.isEmpty)
        #expect(page.items[1].appURL == nil)
        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.list", in: .module))

        let page = try await testClient(transport).epics(epic).comments.list(CommentNote.self)

        #expect(page.items.map(\.text) == ["Ready for review.", nil])
        expectRequest(transport.requests.first, query: ["fields": "id,text"])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.list", in: .module))

        _ = try await testClient(transport).epics(epic).comments.list(
            limit: 5, order: .descending(.createdAt), ids: [Comment.ID(7001), Comment.ID(7003)])

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "created_at", "order_dir": "desc", "ids": "7001,7003",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.list", in: .module))

        _ = try await testClient(transport).epics(epic).comments.list(after: "comment-cursor-two")

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: path,
            query: ["cursor": "comment-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("epics/comments.list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=comment-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var count = 0
        for try await _ in testClient(transport).epics(epic).comments.all(limit: 2) {
            count += 1
        }

        #expect(count == 2)
        #expect(transport.requests.count == 2)
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "comment-cursor-two", "fields": fullFields])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anEmptyIDListIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(fields: [.init(name: "ids", reason: "must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.list(ids: [])
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Replies

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/{comment-public-id}/comments` takes `limit`,
    /// `cursor`, `order_by`, `order_dir`, `filter` and `fields`, and answers a page of `ThreadedComment`.
    /// Observed: Fixtures/epics/comment.replies.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func repliesAreListedUnderTheirComment() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comment.replies", in: .module))

        let page = try await testClient(transport).epics(epic).comments(Comment.ID(7001)).replies.list(limit: 1)

        #expect(page.items[0].parentComment?.id?.rawValue == 7001)
        #expect(page.nextCursor == "reply-cursor-two")
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "\(path)/7001/comments",
            query: ["limit": "1", "fields": fullFields]
        )
    }

    @Test func aNextPageOfRepliesSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comment.replies", in: .module))

        _ = try await testClient(transport).epics(epic).comments(Comment.ID(7001)).replies.list(
            after: "reply-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "\(path)/7001/comments",
            query: ["cursor": "reply-cursor-two", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/{comment-public-id}` answers
    /// `{"entity": ThreadedComment}`.
    /// Observed: Fixtures/epics/comment.entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneCommentDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comment.entity", in: .module))

        let comment = try await testClient(transport).epics(epic).comments(Comment.ID(7001)).get(.full)

        #expect(comment.text == "Ready for review.")
        expectRequest(
            transport.requests.first, method: "GET", path: "\(path)/7001", query: ["fields": fullFields])
    }

    @Test func aMissingCommentMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/epics/101/comments/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(epic).comments(Comment.ID(1)).get()
        }
    }

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/epics/{epic-public-id}/comments` requires `text` (at most 100,000
    /// characters) and takes `author_id`, `external_id` (at most 128) and `parent_comment_id`. It answers 201 with
    /// `{"entity": ThreadedComment}`.
    /// Observed: Fixtures/epics/comment.entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aTopLevelCommentSendsOnlyItsText() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comment.entity", in: .module, status: 201))

        let comment = try await testClient(transport).epics(epic).comments.create(.init(text: "Ready for review."))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: path,
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"text":"Ready for review."}"#
        )
        #expect(comment.id.rawValue == 7001)
    }

    @Test func aReplySendsItsParentAndEveryOptionalFieldUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comment.reply", in: .module, status: 201))
        let author = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

        let reply = try await testClient(transport).epics(epic).comments.create(
            .init(text: "Thanks.", authorID: author, externalID: "ext-1", parentCommentID: Comment.ID(7001)),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: """
                {"author_id":"00000000-0000-4000-8000-000000000001","external_id":"ext-1",\
                "parent_comment_id":7001,"text":"Thanks."}
                """
        )
        #expect(reply.parentComment?.id?.rawValue == 7001)
    }

    /// Known behaviour: the API answers 422 to a reply to a reply, because replies nest one level only. The body is not
    /// recorded; the SDK maps the status to `.validation`, with no field names.
    @Test func aReplyToAReplyIsRejectedWithA422() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "POST", path: "/api/v4/acme/epics/101/comments", status: 422, message: nil))
        ) {
            _ = try await testClient(transport).epics(epic).comments.create(
                .init(text: "Too deep.", parentCommentID: Comment.ID(7002)))
        }
    }

    @Test func aTextOrExternalIDOverTheLimitIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "text", reason: "must be at most 100,000 characters"),
                    .init(name: "external_id", reason: "must be at most 128 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.create(
                .init(text: String(repeating: "a", count: 100_001), externalID: String(repeating: "b", count: 129)))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/{comment-public-id}` takes `text` and
    /// answers `{"entity": ThreadedComment}`.
    /// Observed: Fixtures/epics/comment.entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func updatingTheTextSendsOnlyTheText() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comment.entity", in: .module))

        _ = try await testClient(transport).epics(epic).comments(Comment.ID(7001)).update(
            with: .init(text: .set("Edited.")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "\(path)/7001",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"text":"Edited."}"#
        )
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comment.entity", in: .module))

        _ = try await testClient(transport).epics(epic).comments(Comment.ID(7001)).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aTextOverTheLimitIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "text", reason: "must be at most 100,000 characters")], response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments(Comment.ID(7001)).update(
                with: .init(text: .set(String(repeating: "a", count: 100_001))))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/{comment-public-id}` answers `204` with
    /// no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingACommentSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).epics(epic).comments(Comment.ID(7001)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "\(path)/7001", query: [:])
    }

    @Test func deletingAMissingCommentMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/epics/101/comments/1", status: 404, message: nil))
        ) {
            try await testClient(transport).epics(epic).comments(Comment.ID(1)).delete()
        }
    }
}

/// A model of the tests' own: just a comment's text.
@Entity(EpicComment.Field.self)
private struct CommentNote {
    let id: ShortcutKit.Comment.ID?
    let text: String?
}
