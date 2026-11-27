import Foundation
import ShortcutKit

// An iteration's own `stories` holds the first few only. The list on `client.iterations(id).stories` reads every story, each
// as a `Story.Full`.

/// Prints every story in an iteration in board order, archived ones included.
func printStories(in iteration: Iteration.ID, with client: ShortcutClient) async throws {
    for try await story in client.iterations(iteration).stories.all(order: .ascending(.position), archived: .include) {
        print("\(story.name)\(story.archived ? "  (archived)" : "")")
    }
}
