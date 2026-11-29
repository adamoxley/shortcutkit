import Foundation
import ShortcutKit

// An iteration's `teams` are the teams it is associated with. Teams that own stories in the iteration without being
// associated with it are listed on `client.iterations(id).associatedTeams`, each as a `Team.Full`.

/// Prints the name of every team that has stories in an iteration without being associated with it.
func printAssociatedTeams(of iteration: Iteration.ID, with client: ShortcutClient) async throws {
    for try await team in client.iterations(iteration).associatedTeams.all(order: .ascending(.name)) {
        print(team.name)
    }
}
