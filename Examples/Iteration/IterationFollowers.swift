import Foundation
import ShortcutKit

// An iteration's followers are listed on `client.iterations(id).followers`. Each is a `Member.Full`. The iteration's
// own `followers` field holds the first few only, so use this to read them all.

/// Prints every follower of an iteration, by name.
func printFollowers(of iteration: Iteration.ID, with client: ShortcutClient) async throws {
    for try await follower in client.iterations(iteration).followers.all(order: .ascending(.name)) {
        print("\(follower.name) (@\(follower.mentionName))")
    }
}
