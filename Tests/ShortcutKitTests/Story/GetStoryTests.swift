import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct GetStoryTests {
    private let id = Story.ID(5001)

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}`, operation `getStory`, answers
    /// `{"entity": {...}}`, and `StorySlim` requires `app_url`, `entity_type`, `id`, `name` and `uri`.
    /// Observed: Fixtures/stories/entity.all-fields.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func withNoShapeGivenTheResultIsFullAsTheAPIDefinesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        let story = try await testClient(transport).stories(id).get()

        #expect(story.id == id)
        #expect(story.name == "Draft the welcome email")
        #expect(story.appURL.absoluteString == "https://app.shortcut.com/acme/story/5001")
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories/5001",
            query: ["fields": everyStoryField]
        )
    }

    /// Spec: `Story` declares no required fields, and 14 of its 48 fields are nullable.
    @Test func fullHoldsNonOptionalValuesAndAsksForEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        let story = try await testClient(transport).stories(id).get(.full)

        let kind: Story.Kind = story.storyType
        let position: Int = story.position
        let owners = story.owners.items

        #expect(kind == .feature)
        #expect(position == 1024)
        #expect(owners.first?.name == "Ada Example")
        #expect(story.workflowState.name == "In Progress")
        #expect(story.epic?.id == Epic.ID(101))
        #expect(story.team == nil)
        expectRequest(transport.requests.first, query: ["fields": everyStoryField])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        let story = try await testClient(transport).stories(id).get(StoryEstimate.self)

        #expect(story.estimate == 3)
        expectRequest(transport.requests.first, query: ["fields": "id,name,estimate"])
    }

    @Test func fullFailsWhenTheResponseLeavesOutAField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":5001,"name":"Only a name"}}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories(id).get(.full)
        }
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories/999", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).get()
        }
    }
}

@Entity(Story.Field.self)
private struct StoryEstimate {
    let id: Story.ID
    let name: String
    let estimate: Int?
}
