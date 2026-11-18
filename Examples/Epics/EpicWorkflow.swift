import Foundation
import ShortcutKit

/// Prints the states an epic can be in, in workflow order. The workflow belongs to the workspace, not to any one epic,
/// so it is called on `client.epicWorkflow`. The workflow has no slim form in the API, so `get()` returns an
/// `Epic.Workflow.Full`.
func listEpicStates(with client: ShortcutClient) async throws {
    let workflow = try await client.epicWorkflow.get()
    print("New epics start in: \(workflow.defaultState.name)")

    // With no shape given, a state is an `Epic.State.Slim`: an id, a name and a kind, none of them optional.
    for try await state in client.epicWorkflow.states.all(order: .ascending(.position)) {
        let kind: String

        switch state.kind {
        case .unstarted: kind = "not started"
        case .started: kind = "in progress"
        case .done: kind = "done"
        case .unknown(let value): kind = value
        }

        print("\(state.name)  (\(kind))")
    }
}

/// `.full` returns an `Epic.State.Full`, which has the position, the description and the dates as well. Only `color` is
/// optional, because the API allows null there.
func printStatePositions(with client: ShortcutClient) async throws {
    for try await state in client.epicWorkflow.states.all(.full, order: .ascending(.position)) {
        print("\(state.position). \(state.name)  \(state.color ?? "no colour")")
    }
}

/// Asks for only the fields you need. The result is an `Epic.State.Selection`, so every property but `id` is optional.
func firstStateName(with client: ShortcutClient) async throws -> String? {
    let page = try await client.epicWorkflow.states.list(.fields([.name]), limit: 1, order: .ascending(.position))

    return page.items.first?.name
}
