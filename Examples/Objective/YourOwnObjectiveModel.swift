import Foundation
import ShortcutKit

/// A model of your own. Mark it with `@Entity` and give it the properties you want, named after the objective's
/// fields. Only those fields are requested, and each property's type is checked against the field's: `completedAt` is
/// optional because the API allows null there.
@Entity(Objective.Field.self)
struct ObjectiveProgress {
    let id: Objective.ID
    let name: String
    let state: Objective.State
    let completedAt: Date?
}

func printTheProgress(_ id: Objective.ID, with client: ShortcutClient) async throws {
    let objective = try await client.objectives(id).get(ObjectiveProgress.self)

    print("\(objective.name): \(objective.state.rawValue)")
}
