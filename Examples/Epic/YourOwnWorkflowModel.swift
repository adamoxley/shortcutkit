import Foundation
import ShortcutKit

/// A model of your own for a workflow state. `@Entity` reads its stored properties and writes what the SDK needs: the
/// fields to ask for, and a decoder that reads each one. It must have an `id` of type `Epic.State.ID`.
@Entity(Epic.State.Field.self)
struct StateColor {
    let id: Epic.State.ID
    let name: String
    let color: String?
}

/// A model of your own for the workflow, with an `id` of type `Epic.Workflow.ID`.
@Entity(Epic.Workflow.Field.self)
struct WorkflowDates {
    let id: Epic.Workflow.ID
    let createdAt: Date
    let updatedAt: Date
}

/// Pass the type where you would pass a shape. The request asks for `StateColor.fields` and nothing else, and the
/// result is `StateColor`.
func printStateColors(with client: ShortcutClient) async throws {
    for try await state in client.epicWorkflow.states.all(StateColor.self, order: .ascending(.position)) {
        print(state.name)

        if let color = state.color {
            print("  \(color)")
        }
    }
}

func workflowDates(with client: ShortcutClient) async throws -> WorkflowDates {
    try await client.epicWorkflow.get(WorkflowDates.self)
}
