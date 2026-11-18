import Foundation
import ShortcutKit

/// A model of your own for a workflow state. It declares the fields it needs, and decodes them with the SDK's field
/// enum, so what is asked for and what is read sit in one type. It must have an `id` of type `Epic.State.ID`, which
/// every request asks for.
struct StateColor: FieldsModel {
    static var fields: Fields<Epic.State.Field> {
        [.name, .color]
    }

    let id: Epic.State.ID
    let name: String
    let color: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.State.Field.self)

        id = try container.decode(Epic.State.ID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        color = try container.decodeIfPresent(String.self, forKey: .color)
    }
}

/// A model of your own for the workflow, with an `id` of type `Epic.Workflow.ID`.
struct WorkflowDates: FieldsModel {
    static var fields: Fields<Epic.Workflow.Field> {
        [.createdAt, .updatedAt]
    }

    let id: Epic.Workflow.ID
    let createdAt: Date
    let updatedAt: Date

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Workflow.Field.self)

        id = try container.decode(Epic.Workflow.ID.self, forKey: .id)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }
}

/// Pass the type where you would pass a shape. The request asks for `StateColor.fields` and nothing else, and the result
/// is `StateColor`.
func printStateColors(with client: ShortcutClient) async throws {
    for try await state in client.epicWorkflow.states.all(StateColor.self, order: .ascending(.position)) {
        print("\(state.name)  \(state.color ?? "no colour")")
    }
}

func workflowDates(with client: ShortcutClient) async throws -> WorkflowDates {
    try await client.epicWorkflow.get(WorkflowDates.self)
}
