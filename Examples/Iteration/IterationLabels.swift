import Foundation
import ShortcutKit

// The labels on an iteration itself, not the ones on its stories, are listed on `client.iterations(id).labels`, each
// as a `Label.Full`. The API can read them but cannot set them through V4.

/// Prints the name of every label on an iteration, archived ones included.
func printLabels(in iteration: Iteration.ID, with client: ShortcutClient) async throws {
    for try await label in client.iterations(iteration).labels.all(order: .ascending(.name), archived: .include) {
        print(label.name)
    }
}
