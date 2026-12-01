import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryLinkWriteTests {
    private static let id = StoryLink.ID(701)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/story-links` requires `subject_story_id`, `object_story_id` and `verb`
    /// (`blocks`, `duplicates`, `relates to`) and answers `{"entity": StoryLink}`.
    /// Observed: Fixtures/story-links/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: none. The API answers 400 to `fields` on the story link routes and the spec lists none, so the SDK
    /// sends none.
    @Test func aCreateSendsTheTwoStoriesAndTheVerb() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/entity", in: .module, status: 201))

        let link = try await testClient(transport).storyLinks.create(
            .init(subjectStoryID: Story.ID(5001), objectStoryID: Story.ID(5002), verb: .relatesTo))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/story-links",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"object_story_id":5002,"subject_story_id":5001,"verb":"relates to"}"#
        )
        #expect(link.id.rawValue == 701)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/story-links/{story-link-public-id}` takes `object_story_id`,
    /// `subject_story_id` and `verb`, and answers `{"entity": StoryLink}`.
    /// Observed: Fixtures/story-links/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: none. The API answers 400 to `fields` on the story link routes and the spec lists none, so the SDK
    /// sends none.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/entity", in: .module))

        _ = try await testClient(transport).storyLinks(Self.id).update(with: .init(verb: .set(.duplicates)))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/story-links/701",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"verb":"duplicates"}"#
        )
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("story-links/entity", in: .module))

        _ = try await testClient(transport).storyLinks(Self.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/story-links/{story-link-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: none. Validated against the live API.
    @Test func deletingAStoryLinkSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).storyLinks(Self.id).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/story-links/701", query: [:])
    }

    @Test func deletingAMissingStoryLinkMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/story-links/1", status: 404, message: nil))
        ) {
            try await testClient(transport).storyLinks(StoryLink.ID(1)).delete()
        }
    }
}
