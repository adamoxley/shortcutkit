import Foundation
import ShortcutKit

// A story's own `iterations` holds ten entries at most. The list on `client.stories(id).iterations` reads every one,
// each as an `Iteration.Full`.

/// Prints every iteration a story has been in, most recently changed first.
func printIterations(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await iteration in client.stories(story).iterations.all(order: .descending(.updatedAt)) {
        print("\(iteration.name): \(iteration.startDate) to \(iteration.endDate)")
    }
}
