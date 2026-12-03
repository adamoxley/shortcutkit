import Foundation
import ShortcutKit

/// Creates up to 100 stories in one call. The page that comes back holds every new story. A name outside the limits
/// throws `.validation` before anything is sent, naming the story by its place in the list, such as `stories[1].name`.
func createSeveralStories(in state: WorkflowState.ID, with client: ShortcutClient) async throws -> [Story.ID] {
    let page = try await client.stories.create([
        .init(name: "Write the runbook", workflowStateID: state, storyType: .chore),
        .init(name: "Draft the welcome email", workflowStateID: state),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 stories in one call, each with its id and the fields to change. Only the fields you set are sent. The
/// page that comes back holds the stories updated that are not archived,
/// so one this update archives is left off it. `archived: .include` puts archived ones on the page too.
func archiveAndRenameStories(
    keeping kept: Story.ID, archiving old: Story.ID, with client: ShortcutClient
) async throws {
    _ = try await client.stories.update([
        .init(id: kept, fields: .init(name: .set("Write the runbook v2"))),
        .init(id: old, fields: .init(archived: .set(true))),
    ])
}

/// Deletes up to 100 stories in one call. A story has to be archived first, or the API refuses and none is deleted. Pass
/// `force: true` to delete stories that are not archived. An id that is not a story throws `.validation`, and none of
/// them is deleted.
func deleteSeveralStories(_ ids: [Story.ID], with client: ShortcutClient) async throws {
    try await client.stories.delete(ids, force: true)
}
