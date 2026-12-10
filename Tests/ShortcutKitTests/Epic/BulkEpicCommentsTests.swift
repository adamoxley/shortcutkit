import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkEpicCommentsTests {
    private let epic = Epic.ID(101)
    private let path = "/api/v4/acme/epics/101/comments/bulk"
    private let writtenFields =
        "id,text,deleted,author,created_at,updated_at,parent_comment,comments,epic,app_url,external_id,"
        + "mentioned_members,mentioned_teams"
    private static let first = Comment.ID(701)
    private static let second = Comment.ID(702)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/bulk` takes `{"comments": [...]}` with 1 to
    /// 100 items, each the same as a single create's body. It takes `limit`, `order_by`, `order_dir`, `filter` and
    /// `fields`, and answers 201 with a page.
    /// Observed: Fixtures/epics/comments.bulk-created.json, redacted from a live response. The page holds only the
    /// comments created, and `limit` as large as their number puts them all on it. Without `uri` in `fields` it answers
    /// 201. With `uri` it answers 500 `{"message":"Internal Server Error"}` after creating the comments, seen again on
    /// 2026-12-10, so the SDK never asks for it.
    /// Discrepancy: the 500 on `uri`, which is finding 29. Validated against the live API.
    @Test func eachCommentIsSentUnderCommentsAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).epics(epic).comments.create([
            .init(text: "Kicking this off.", externalID: "bulk-1"),
            .init(text: "Scope is agreed.", externalID: "bulk-2"),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: path,
            query: ["limit": "2", "fields": writtenFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"comments":[{"external_id":"bulk-1","text":"Kicking this off."},\
                {"external_id":"bulk-2","text":"Scope is agreed."}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.first, Self.second])
        #expect(page.items.map(\.text) == ["Kicking this off.", "Scope is agreed."])
        #expect(page.items.allSatisfy { $0.uri == nil })
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).epics(epic).comments.create(
            [.init(text: "Kicking this off.")], BulkCommentText.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,text"])
        #expect(page.items.map(\.text) == ["Kicking this off.", "Scope is agreed."])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let comments = (0..<count).map { EpicComment.Create(text: "Comment \($0)") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comments", reason: "must be 1 to 100 comments")], response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.create(comments)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aCommentOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comments[1].text", reason: "must be at most 100,000 characters")],
                response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.create([
                .init(text: "Fine"), .init(text: String(repeating: "x", count: 100_001)),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    /// The API creates the comments and then answers 500 when `uri` is asked for, so `.full`, which includes it, is
    /// refused before anything is sent.
    @Test func aShapeThatAsksForTheURIIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "fields", reason: "must not include uri, which the API fails on")],
                response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.create(
                [.init(text: "Kicking this off.")], .full)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 400))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: path, status: 400, message: nil))
        ) {
            _ = try await testClient(transport).epics(epic).comments.create([.init(text: "Kicking this off.")])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/bulk` takes `{"comments": [...]}` with 1 to
    /// 100 items, each an `id` and the `text` of a single update. It takes the list parameters and answers 200 with a
    /// page of the updated comments.
    /// Observed: Fixtures/epics/comments.bulk-updated.json, redacted from a live response, with `uri` left out of
    /// `fields` as for a create.
    /// Discrepancy: the same 500 on `uri` as a create. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.bulk-updated", in: .module))

        let page = try await testClient(transport).epics(epic).comments.update([
            .init(id: Self.first, fields: .init(text: .set("Kicking this off, now with a plan."))),
            .init(id: Self.second, fields: .init(text: .set("Scope is agreed, with one cut."))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: path,
            query: ["limit": "2", "fields": writtenFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"comments":[{"id":701,"text":"Kicking this off, now with a plan."},\
                {"id":702,"text":"Scope is agreed, with one cut."}]}
                """
        )
        #expect(page.items.map(\.text) == ["Kicking this off, now with a plan.", "Scope is agreed, with one cut."])
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/comments.bulk-updated", in: .module))

        _ = try await testClient(transport).epics(epic).comments.update([.init(id: Self.first, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"comments":[{"id":701}]}"#)
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { EpicComment.BulkUpdate(id: Comment.ID($0 + 1), fields: EpicComment.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comments", reason: "must be 1 to 100 comments")], response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateShapeThatAsksForTheURIIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "fields", reason: "must not include uri, which the API fails on")],
                response: nil)
        ) {
            _ = try await testClient(transport).epics(epic).comments.update(
                [.init(id: Self.first, fields: .init())], .full)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/bulk` takes `{"comment_ids": [...]}` with
    /// 1 to 100 ids, and answers 204.
    /// Observed: the comments are deleted with a 204, and one that is already deleted is accepted again. An id that is
    /// not a comment, or that belongs to another epic, answers 422 and deletes none of them, and an empty list
    /// answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderCommentIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).epics(epic).comments.delete([Comment.ID(701), Comment.ID(702)])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: path,
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"comment_ids":[701,702]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comment_ids", reason: "must be 1 to 100 comments")], response: nil)
        ) {
            try await testClient(transport).epics(epic).comments.delete((0..<count).map { Comment.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotACommentOfTheEpicMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: comment_ids=|679|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: path, status: 422, message: "Invalid param: comment_ids=|679|"))
        ) {
            try await testClient(transport).epics(epic).comments.delete([Comment.ID(679)])
        }
    }
}

/// A model of the tests' own: just a comment's text.
@Entity(EpicComment.Field.self)
private struct BulkCommentText {
    let id: ShortcutKit.Comment.ID?
    let text: String?
}
