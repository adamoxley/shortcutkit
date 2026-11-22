import Foundation
import ShortcutKit

// A story is created from one `Story.Create` value. The API needs a name and the workflow state the story starts in.
// Every other field is optional, and a field you leave `nil` is left out of the request. The new story comes back as a
// `Story.Full`.

/// The least a story needs.
func createStory(named name: String, in state: WorkflowState.ID, with client: ShortcutClient) async throws
    -> Story.Full
{
    try await client.stories.create(.init(name: name, workflowStateID: state))
}

/// A story with a type, an estimate, an epic, an owner and a checklist. A name outside 1 to 512 characters, or a
/// checklist item outside 1 to 2,048, throws `.validation` before anything is sent.
func createFeature(
    named name: String,
    in state: WorkflowState.ID,
    epic: Epic.ID,
    owner: Member.ID,
    with client: ShortcutClient
) async throws -> Story.Full {
    try await client.stories.create(
        .init(
            name: name,
            workflowStateID: state,
            checklistItems: [
                .init(description: "Write the first draft"),
                .init(description: "Get it reviewed", completed: false),
            ],
            epicID: epic,
            estimate: 3,
            ownerIDs: [owner],
            storyType: .feature
        ))
}

/// Links the new story to another. `.init(.blocks, object: other)` makes the new story block `other`, and
/// `.init(.blocks, subject: other)` makes `other` block the new story. `setPosition` puts the new story first in its
/// workflow state.
func createBlocker(
    named name: String,
    blocking other: Story.ID,
    in state: WorkflowState.ID,
    with client: ShortcutClient
) async throws -> Story.Full {
    try await client.stories.create(
        .init(
            name: name,
            workflowStateID: state,
            setPosition: .first,
            storyLinks: [.init(.blocks, object: other)]
        ))
}

/// Gets the new story back in another shape, passed after the value. Each is a `Story.Full`.
func createAndReadBack(named name: String, in state: WorkflowState.ID, with client: ShortcutClient) async throws
    -> Story.Full
{
    try await client.stories.create(.init(name: name, workflowStateID: state), .full)
}

/// Creates a sub-task of a story. The parent is named once, in the path, and the sub-task takes the same fields as any
/// story. The API rejects a sub-task as a parent, and a story that has sub-tasks becoming a sub-task, with
/// `.validation`. Read a sub-task's parent from `parentStory`, and a parent's sub-tasks from `subTaskStories`.
func createASubtask(
    of parent: Story.ID,
    named name: String,
    in state: WorkflowState.ID,
    with client: ShortcutClient
) async throws -> Story.Full {
    try await client.stories(parent).subtasks.create(.init(name: name, workflowStateID: state))
}
