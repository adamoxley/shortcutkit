import Foundation
import ShortcutKit

// An objective's owners are listed on `client.objectives(id).owners`. Each is a `Member.Full`. The objective's own
// `owners` field, on `Objective.Full`, holds the first few only, so use this to read them all.

/// Prints every owner of an objective, by name.
func printOwners(of objective: Objective.ID, with client: ShortcutClient) async throws {
    for try await owner in client.objectives(objective).owners.all(order: .ascending(.name)) {
        print("\(owner.name) (@\(owner.mentionName))")
    }
}

/// Whether a member owns an objective, including disabled members.
func isOwner(_ member: Member.ID, of objective: Objective.ID, with client: ShortcutClient) async throws -> Bool {
    for try await owner in client.objectives(objective).owners.all(disabled: .include) where owner.id == member {
        return true
    }

    return false
}
