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
