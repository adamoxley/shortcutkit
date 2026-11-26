import Foundation
import ShortcutKit

// A story's own `subTaskStories` holds ten entries at most. `client.stories(id).subtasks` reads every sub-task, each as a
// `Story.Full`, and creates one.

/// Prints every sub-task of a story in board order, archived ones included.
func printSubtasks(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await subtask in client.stories(story).subtasks.all(order: .ascending(.position), archived: .include) {
        print("\(subtask.name)\(subtask.archived ? "  (archived)" : "")")
    }
}
