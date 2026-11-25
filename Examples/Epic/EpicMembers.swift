import Foundation
import ShortcutKit

// An epic's followers and owners are listed on `client.epics(id).followers` and `.owners`, and the objectives it
// belongs to on `.objectives`. Followers and owners are `Member.Full` values, and objectives are `Objective.Slim`
// values. The epic's own `followers` and `owners` fields hold the first few only, so use these to read them all.

/// Prints every follower of an epic, by name.
func printFollowers(of epic: Epic.ID, with client: ShortcutClient) async throws {
    for try await follower in client.epics(epic).followers.all(order: .ascending(.name)) {
        print("\(follower.name) (@\(follower.mentionName))")
    }
}

/// Prints every owner of an epic, including disabled members.
func printEpicOwners(of epic: Epic.ID, with client: ShortcutClient) async throws {
    for try await owner in client.epics(epic).owners.all(disabled: .include) {
        print(owner.name)
    }
}

/// Prints the name of every objective an epic belongs to, archived ones included.
func printObjectives(of epic: Epic.ID, with client: ShortcutClient) async throws {
    for try await objective in client.epics(epic).objectives.all(archived: .include) {
        print(objective.name)
    }
}
