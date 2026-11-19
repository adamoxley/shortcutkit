import Foundation
import ShortcutKit

// An update is one `Story.Update` value. Every field starts as unchanged, so only the fields you set are sent. The
// updated story comes back as a `Story.Slim`, or in the shape you pass after `with:`, such as `.full`.

/// Changes the name and nothing else.
func renameStory(_ id: Story.ID, to name: String, with client: ShortcutClient) async throws -> Story.Slim {
    try await client.stories(id).update(with: .init(name: .set(name)))
}

/// Moves a story to another workflow state, and to the top of it.
func moveStory(_ id: Story.ID, to state: WorkflowState.ID, with client: ShortcutClient) async throws -> Story.Slim {
    try await client.stories(id).update(with: .init(setPosition: .set(.first), workflowStateID: .set(state)))
}

/// Sets an estimate, and clears it again. Only a field the API can clear has a `clear`: an estimate does, and a name
/// doesn't, so `Story.Update(name: .clear)` doesn't compile.
func estimateStory(_ id: Story.ID, as points: Int, with client: ShortcutClient) async throws -> Story.Slim {
    try await client.stories(id).update(with: .init(estimate: .set(points)))
}

func removeEstimate(from id: Story.ID, with client: ShortcutClient) async throws -> Story.Slim {
    try await client.stories(id).update(with: .init(estimate: .clear))
}

/// Takes a story out of its epic, and makes it a sub-task of another story.
func removeFromEpic(_ id: Story.ID, with client: ShortcutClient) async throws -> Story.Slim {
    try await client.stories(id).update(with: .init(epicID: .clear))
}

func makeSubTask(_ id: Story.ID, of parent: Story.ID, with client: ShortcutClient) async throws -> Story.Slim {
    try await client.stories(id).update(with: .init(parentStoryID: .set(parent)))
}

/// Changes a list without replacing it: add one label and remove another. A list can also be replaced as a whole with
/// `.replace(with:)`.
func changeLabels(
    of id: Story.ID,
    adding added: Label.ID,
    removing removed: Label.ID,
    with client: ShortcutClient
) async throws -> Story.Slim {
    try await client.stories(id).update(
        with: .init(labelIDs: CollectionMutation(additions: [added], removals: [removed])))
}

/// Several fields in one request: archive a story and rename it.
func archiveStory(_ id: Story.ID, renamedTo name: String, with client: ShortcutClient) async throws -> Story.Slim {
    try await client.stories(id).update(with: .init(archived: .set(true), name: .set(name)))
}

/// Gets the updated story back in another shape, passed after `with:`.
func renameAndReadBack(_ id: Story.ID, to name: String, with client: ShortcutClient) async throws -> Story.Full {
    try await client.stories(id).update(with: .init(name: .set(name)), .full)
}
