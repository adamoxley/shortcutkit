import Foundation
import ShortcutKit

// The labels on the stories in an iteration are listed on `client.iterations(id).labels`, each as a `Label.Full`.

/// Prints the name of every label used in an iteration, archived ones included.
func printLabels(in iteration: Iteration.ID, with client: ShortcutClient) async throws {
    for try await label in client.iterations(iteration).labels.all(order: .ascending(.name), archived: .include) {
        print(label.name)
    }
}
