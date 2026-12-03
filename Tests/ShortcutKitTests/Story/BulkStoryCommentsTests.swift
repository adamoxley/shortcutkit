import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkStoryCommentsTests {
    private let fullFields =
        "id,text,deleted,author,created_at,updated_at,parent_comment,position,reactions,story,app_url,uri,"
        + "external_id,mentioned_members,mentioned_teams"
    private let story = Story.ID(5001)
    private let path = "/api/v4/acme/stories/5001/comments/bulk"
    private static let first = Comment.ID(722)
    private static let second = Comment.ID(723)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/stories/{story-public-id}/comments/bulk` takes `{"comments": [...]}` with 1
    /// to 100 items, each the same as a single create's body. It takes `limit`, `order_by` (`position`), `order_dir`,
    /// `filter` (`all`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/stories/comments.bulk-created.json, redacted from a live response. The page holds only the
    /// comments created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and
    /// creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachCommentIsSentUnderCommentsAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comments.bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).stories(story).comments.create([
            .init(text: "Looks good to me.", externalID: "bulk-1"), .init(text: "Ship it."),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: path,
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"comments":[{"external_id":"bulk-1","text":"Looks good to me."},{"text":"Ship it."}]}"#
        )
        #expect(page.items.map(\.id) == [Self.first, Self.second])
        #expect(page.items.map(\.text) == ["Looks good to me.", "Ship it."])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comments.bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).stories(story).comments.create(
            [.init(text: "Looks good.")], BulkCommentText.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,text"])
        #expect(page.items.map(\.text) == ["Looks good to me.", "Ship it."])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let comments = (0..<count).map { StoryComment.Create(text: "Comment \($0)") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comments", reason: "must be 1 to 100 comments")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).comments.create(comments)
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
            _ = try await testClient(transport).stories(story).comments.create([
                .init(text: "Fine"), .init(text: String(repeating: "x", count: 100_001)),
            ])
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
            _ = try await testClient(transport).stories(story).comments.create([.init(text: "Looks good.")])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/stories/{story-public-id}/comments/bulk` takes `{"comments": [...]}` with 1
    /// to 100 items, each an `id` and the `text` of a single update. It takes the list parameters and answers 200 with a
    /// page of the updated comments.
    /// Observed: Fixtures/stories/comments.bulk-updated.json, redacted from a live response. An id that is not a comment
    /// of the story answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comments.bulk-updated", in: .module))

        let page = try await testClient(transport).stories(story).comments.update([
            .init(id: Self.first, fields: .init(text: .set("Looks good to me, with one change."))),
            .init(id: Self.second, fields: .init(text: .set("Ship it, after the checks."))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: path,
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"comments":[{"id":722,"text":"Looks good to me, with one change."},\
                {"id":723,"text":"Ship it, after the checks."}]}
                """
        )
        #expect(page.items.map(\.text) == ["Looks good to me, with one change.", "Ship it, after the checks."])
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/comments.bulk-updated", in: .module))

        _ = try await testClient(transport).stories(story).comments.update([.init(id: Self.first, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"comments":[{"id":722}]}"#)
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { StoryComment.BulkUpdate(id: Comment.ID($0 + 1), fields: StoryComment.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comments", reason: "must be 1 to 100 comments")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).comments.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotACommentOfTheStoryMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "PATCH", path: path, status: 422, message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).stories(story).comments.update([
                .init(id: Comment.ID(999_999_999), fields: .init())
            ])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/stories/{story-public-id}/comments/bulk` takes `{"comment_ids": [...]}`
    /// with 1 to 100 ids, and answers 204.
    /// Observed: the comments are deleted with a 204, and one that is already deleted is accepted again. An id that is
    /// not a comment of the story answers 422 and deletes none of them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderCommentIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories(story).comments.delete([Self.first, Self.second])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: path,
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"comment_ids":[722,723]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comment_ids", reason: "must be 1 to 100 comments")], response: nil)
        ) {
            try await testClient(transport).stories(story).comments.delete((0..<count).map { Comment.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotACommentOfTheStoryMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid param: comment_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: path, status: 422, message: "Invalid param: comment_ids=|999999999|"))
        ) {
            try await testClient(transport).stories(story).comments.delete([Comment.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just a comment's text.
@Entity(StoryComment.Field.self)
private struct BulkCommentText {
    let id: ShortcutKit.Comment.ID?
    let text: String?
}
