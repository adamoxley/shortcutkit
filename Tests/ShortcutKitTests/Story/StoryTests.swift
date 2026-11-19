import Foundation
import ShortcutKit
import Testing

@Suite struct StoryTests {
    private struct Reply<Entity: Decodable>: Decodable {
        let entity: Entity
    }

    private let decoder = ResponseDecoder.make()

    private func decode<Model: Decodable>(_ type: Model.Type, from fixture: String = "stories/entity.all-fields") throws
        -> Model
    {
        try decoder.decode(Reply<Model>.self, from: Fixture.data(named: fixture, in: .module)).entity
    }

    /// Spec: `StorySlim` requires `app_url`, `entity_type`, `id`, `name` and `uri`.
    /// Observed: Fixtures/stories/entity.all-fields.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aSlimStoryHoldsTheFieldsTheAPIDefines() throws {
        let story = try decode(Story.Slim.self)

        #expect(story.id == Story.ID(5001))
        #expect(story.name == "Draft the welcome email")
        #expect(story.appURL.absoluteString == "https://app.shortcut.com/acme/story/5001")
        #expect(story.uri.absoluteString == "https://api.app.shortcut.com/api/v4/acme/stories/5001")
        #expect(Story.Slim.fields.names == ["id", "name", "app_url", "uri"])
    }

    /// Spec: `Story` declares no required fields, and 14 of its 48 fields are nullable.
    @Test func aFullStoryHoldsNonOptionalValuesExceptWhereTheAPIAllowsNull() throws {
        let story = try decode(Story.Full.self)

        let name: String = story.name
        let blocker: Bool = story.blocker
        let createdAt: Date = story.createdAt
        let position: Int = story.position
        let kind: Story.Kind = story.storyType
        let workflowState: WorkflowState.Slim = story.workflowState

        #expect(name == "Draft the welcome email")
        #expect(blocker == true)
        #expect(createdAt.timeIntervalSince1970 > 0)
        #expect(position == 1024)
        #expect(kind == .feature)
        #expect(workflowState.workflowName == "Standard")
        #expect(story.requester.name == "Ada Example")
        #expect(story.workflow.name == "Standard")
    }

    @Test func theFieldsTheAPIAllowsToBeNullAreOptional() throws {
        let story = try decode(Story.Full.self)

        let estimate: Int? = story.estimate
        let epic: Epic.Slim? = story.epic
        let project: Project.Slim? = story.project

        #expect(estimate == 3)
        #expect(epic?.id == Epic.ID(101))
        #expect(project?.name == "Growth")
        #expect(story.deadline != nil)
        #expect(story.completedAt == nil)
        #expect(story.completedAtOverride == nil)
        #expect(story.externalID == nil)
        #expect(story.parentStory == nil)
        #expect(story.startedAtOverride == nil)
        #expect(story.storyTemplate == nil)
        #expect(story.team == nil)
    }

    @Test func theEmbeddedListsKeepTheirTotalsAndTypedItems() throws {
        let story = try decode(Story.Full.self)

        #expect(story.checklistItems.items.first?.description == "Check the tone")
        #expect(story.checklistItems.total == 3)
        #expect(story.branches.items.first?.name == "sc-5001/draft-the-welcome-email")
        #expect(story.commits.items.first?.message == "Add the draft")
        #expect(story.customFieldValues.items.first?.field.name == "Priority")
        #expect(story.customFieldValues.items.first?.value == "High")
        #expect(story.externalLinks.items.first?.value.absoluteString == "https://example.com/issues/42")
        #expect(story.storyLinks.items.first?.verb == "blocks")
        #expect(story.storyLinks.items.first?.object.id == Story.ID(5002))
        #expect(story.subTaskStories.items.first?.id == Story.ID(5003))
        #expect(story.mentionedMembers.items.isEmpty)
    }

    @Test func aFullStoryFailsWhenTheResponseLeavesOutAField() {
        let data = Data(#"{"entity":{"id":5001,"name":"Only a name"}}"#.utf8)

        #expect(throws: DecodingError.self) {
            try decoder.decode(Reply<Story.Full>.self, from: data)
        }
    }

    @Test func fullAsksForEveryFieldTheAPIDescribes() {
        #expect(Story.Full.fields.names?.count == 48)
        #expect(Story.Full.fields.names?.first == "id")
        #expect(Story.Full.fields.names?.contains("custom_field_values") == true)
        #expect(Story.Full.fields.names?.contains("entity_type") == false)
    }

    @Test func yourOwnModelCanAskForTheFieldsItNeeds() throws {
        let summary = try decode(StorySummary.self)

        #expect(summary.name == "Draft the welcome email")
        #expect(summary.storyType == .feature)
        #expect(summary.estimate == 3)
        #expect(StorySummary.fields.names == ["id", "name", "story_type", "estimate"])
    }
}

@Entity(Story.Field.self)
private struct StorySummary {
    let id: Story.ID
    let name: String
    let storyType: Story.Kind
    let estimate: Int?
}
