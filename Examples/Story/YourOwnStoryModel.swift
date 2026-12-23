import Foundation
import ShortcutKit

/// Your own model for the fields a view needs. `@Entity` writes the request and the decoding from the properties, and
/// the compiler checks each one against `Story.Field`: a name that isn't a field doesn't compile, and neither does a
/// type that differs from the field's, so `estimate` has to be an `Int?` because the API allows null there.
@Entity(Story.Field.self)
struct StoryCard {
    let id: Story.ID
    let name: String
    let storyType: Story.Kind
    let estimate: Int?
    let workflowState: WorkflowState.Slim
}

/// Gets one story as your model. The request asks for `id,name,story_type,estimate,workflow_state` and nothing else.
func showCard(_ id: Story.ID, with client: ShortcutClient) async throws {
    let card = try await client.stories(id).get(StoryCard.self)

    print("\(card.name) [\(card.storyType.rawValue), \(card.workflowState.name)]")
}

/// Creates a story and gets it back as your model, and updates one the same way.
func createCard(named name: String, in state: WorkflowState.ID, with client: ShortcutClient) async throws -> StoryCard {
    try await client.stories.create(.init(name: name, workflowStateID: state), StoryCard.self)
}

func renameCard(_ id: Story.ID, to name: String, with client: ShortcutClient) async throws -> StoryCard {
    try await client.stories(id).update(with: .init(name: .set(name)), StoryCard.self)
}

// MARK: - Names of your own with @Key

/// A model whose properties are named for your own code. `@Key` says which field of the story a property reads:
/// `title` reads `name`, and `kind` reads `story_type`. Without `@Key`, as in `StoryCard` above, a property is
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
        print("#\(card.id)  \(card.title)  [\(card.kind.rawValue), \(card.state.name)]")

        if let points = card.points {
            print("  \(points) points")
        }
    }
}

/// It works wherever a shape does: getting one story, creating one, and updating one.
func finishAStory(_ id: Story.ID, with client: ShortcutClient, done: WorkflowState.ID) async throws -> StoryRow {
    try await client.stories(id).update(with: .init(workflowStateID: .set(done)), StoryRow.self)
}
