import Foundation
import ShortcutKit

// The iterations in progress for the signed-in member are listed on `client.iterations.current`, each as an
// `Iteration.Full`. When none is current the API answers HTTP 404, and the list throws `.notFound`.

/// Prints the iterations in progress for the signed-in member, or says there are none.
func printCurrentIterations(with client: ShortcutClient) async throws {
    do {
        for try await iteration in client.iterations.current.all() {
            print("\(iteration.name): \(iteration.startDate) to \(iteration.endDate)")
        }
    } catch ShortcutError.notFound {
        print("No iteration is in progress for your teams")
    }
}
