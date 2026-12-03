import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkStoryLinksTests {
    private let fullFields = "id,subject,verb,object,created_at,updated_at,uri"
    private static let blocks = StoryLink.ID(500_000_039)
    private static let relates = StoryLink.ID(500_000_040)
    private let runbook = Story.ID(737)
    private let email = Story.ID(738)
    private let plan = Story.ID(739)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/story-links/bulk` takes `{"story_links": [...]}` with 1 to 100 items, each
    /// the same as a single create's body. It takes `limit`, `order_by` (`updated_at`), `order_dir`, `filter` (`all`)
    /// and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/story-links/bulk-created.json, redacted from a live response. The page holds only the story
    /// links created, and `limit` as large as their number puts them all on it. The list and bulk routes take `fields`,
    /// although the single routes answer 400 to it.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachLinkIsSentUnderStoryLinksAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).storyLinks.create([
            .init(subjectStoryID: runbook, objectStoryID: email, verb: .blocks),
            .init(subjectStoryID: email, objectStoryID: plan, verb: .relatesTo),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/story-links/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"story_links":[{"object_story_id":738,"subject_story_id":737,"verb":"blocks"},\
                {"object_story_id":739,"subject_story_id":738,"verb":"relates to"}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.blocks, Self.relates])
        #expect(page.items.map(\.verb) == [.blocks, .relatesTo])
        #expect(page.items.map(\.subject.id) == [runbook, email])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).storyLinks.create(
            [.init(subjectStoryID: runbook, objectStoryID: email, verb: .blocks)], BulkLinkVerb.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,verb"])
        #expect(page.items.map(\.verb) == [.blocks, .relatesTo])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let links = (0..<count).map { _ in
            StoryLink.Create(subjectStoryID: runbook, objectStoryID: email, verb: .blocks)
        }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "story_links", reason: "must be 1 to 100 story links")], response: nil)
        ) {
            _ = try await testClient(transport).storyLinks.create(links)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 400))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "POST", path: "/api/v4/acme/story-links/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).storyLinks.create([
                .init(subjectStoryID: runbook, objectStoryID: email, verb: .blocks)
            ])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/story-links/bulk` takes `{"story_links": [...]}` with 1 to 100 items, each
    /// an `id` and the fields of a single update. It takes the list parameters and answers 200 with a page of the
    /// updated story links.
    /// Observed: Fixtures/story-links/bulk-updated.json, redacted from a live response. An id that is not a story link
    /// answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/bulk-updated", in: .module))

        let page = try await testClient(transport).storyLinks.update([
            .init(id: Self.blocks, fields: .init(verb: .set(.duplicates))),
            .init(id: Self.relates, fields: .init(objectStoryID: .set(runbook))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/story-links/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"story_links":[{"id":500000039,"verb":"duplicates"},{"id":500000040,"object_story_id":737}]}"#
        )
        #expect(page.items.map(\.verb) == [.duplicates, .relatesTo])
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/bulk-updated", in: .module))

        _ = try await testClient(transport).storyLinks.update([.init(id: Self.blocks, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"story_links":[{"id":500000039}]}"#)
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { StoryLink.BulkUpdate(id: StoryLink.ID($0 + 1), fields: StoryLink.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "story_links", reason: "must be 1 to 100 story links")], response: nil)
        ) {
            _ = try await testClient(transport).storyLinks.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAStoryLinkMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/story-links/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).storyLinks.update([
                .init(id: StoryLink.ID(999_999_999), fields: .init())
            ])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/story-links/bulk` takes `{"story_link_ids": [...]}` with 1 to 100 ids, and
    /// answers 204.
    /// Observed: the story links are deleted with a 204. An id that is not a story link answers 422 and deletes none
    /// of them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderStoryLinkIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).storyLinks.delete([Self.blocks, Self.relates])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/story-links/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"story_link_ids":[500000039,500000040]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "story_link_ids", reason: "must be 1 to 100 story links")], response: nil)
        ) {
            try await testClient(transport).storyLinks.delete((0..<count).map { StoryLink.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAStoryLinkMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid param: story_link_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/story-links/bulk", status: 422,
                    message: "Invalid param: story_link_ids=|999999999|"))
        ) {
            try await testClient(transport).storyLinks.delete([StoryLink.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just a story link's verb.
@Entity(StoryLink.Field.self)
private struct BulkLinkVerb {
    let id: StoryLink.ID
    let verb: StoryLink.Verb
}
