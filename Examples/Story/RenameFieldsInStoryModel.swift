import Foundation
import ShortcutKit

/// A model whose properties are named for your own code. `@Key` says which field of the story a property reads:
/// `title` reads `name`, and `kind` reads `story_type`. Without `@Key`, as in `YourOwnStoryModel.swift`, a property is
/// named after its field.
///
/// The argument is a field of `Story.Field`, so a field that doesn't exist doesn't compile, and neither does a type
/// that differs from the field's. `deadline` and `estimate` allow null, so their properties are optional. `id` is
/// always read from the field `id`, so it is never keyed.
@Entity(Story.Field.self)
struct StoryRow {
    let id: Story.ID
    @Key(Story.Field.name) let title: String
    @Key(Story.Field.storyType) let kind: Story.Kind
    @Key(Story.Field.workflowState) let state: WorkflowState.Slim
    @Key(Story.Field.deadline) let dueDate: Date?
    @Key(Story.Field.estimate) let points: Int?
    @Key(Story.Field.updatedAt) let lastChanged: Date
}

/// Pass the type where you would pass a shape. The request asks for the API's names for the fields, and the result is
/// your model.
func printStoryRows(with client: ShortcutClient) async throws {
    for try await card in client.stories.all(StoryRow.self, limit: 50, order: .descending(.updatedAt)) {
        print("#\(card.id)  \(card.title)  [\(card.kind.rawValue), \(card.state.name)]  \(card.points ?? 0) points")
    }
}

/// It works wherever a shape does: getting one story, creating one, and updating one.
func finishAStory(_ id: Story.ID, with client: ShortcutClient, done: WorkflowState.ID) async throws -> StoryRow {
    try await client.stories(id).update(with: .init(workflowStateID: .set(done)), StoryRow.self)
}
