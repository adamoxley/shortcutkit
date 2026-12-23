import Foundation
import ShortcutKit

/// Gets one objective. It is a `Objective.Full`. A missing objective throws `.notFound`.
func printAnObjective(_ id: Objective.ID, with client: ShortcutClient) async throws {
    let objective = try await client.objectives(id).get()

    print("\(objective.name) is \(objective.state.rawValue)")

    if let completedAt = objective.completedAt {
        print("Completed \(completedAt.formatted())")
    }
}

/// Creates an objective from one typed value. Only the name is needed.
func createAnObjective(with client: ShortcutClient, owner: Member.ID) async throws -> Objective.Full {
    try await client.objectives.create(
        .init(
            name: "Grow activation",
            description: "Make onboarding the best part of the product.",
            ownerIDs: [owner],
            state: .inProgress
        )
    )
}

/// Changes some fields and leaves the rest. Only what you set is sent. An override can be set or cleared, and owners,
/// teams and categories can be replaced, added to and removed from.
func finishAnObjective(_ id: Objective.ID, with client: ShortcutClient) async throws {
    _ = try await client.objectives(id).update(with: .init(startedAtOverride: .clear, state: .set(.done)))
}

/// Archives an objective, which is how it is left out of the default list.
func archiveAnObjective(_ id: Objective.ID, with client: ShortcutClient) async throws {
    _ = try await client.objectives(id).update(with: .init(archived: .set(true)))
}

/// Deletes an objective. A missing one throws `.notFound`.
func deleteAnObjective(_ id: Objective.ID, with client: ShortcutClient) async throws {
    try await client.objectives(id).delete()
}
