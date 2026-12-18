import Foundation
import ShortcutKit

// The iterations in progress for the signed-in member are listed on `client.iterations.current`, each as an
// `Iteration.Full`. When none is current the list is empty.

/// Prints the iterations in progress for the signed-in member, or says there are none.
func printCurrentIterations(with client: ShortcutClient) async throws {
    var found = false

    for try await iteration in client.iterations.current.all() {
        found = true
        print("\(iteration.name): \(iteration.startDate) to \(iteration.endDate)")
    }

    if !found {
        print("No iteration is in progress for your teams")
    }
}
