import Foundation
import ShortcutKit

// The epic workflow belongs to the workspace, not to any one epic, so it is called on `client.epicWorkflow` and its
// states on `client.epicWorkflow.states`. The workflow has no slim form in the API, so with no shape given it returns an
// `Epic.Workflow.Full`. A state returns an `Epic.State.Slim` when no shape is given, an `Epic.State.Full` for `.full`,
// or your own model when you pass its type.

/// Prints the states an epic can be in, in workflow order. With no shape given, a state is an `Epic.State.Slim`: an id,
/// a name and a type, none of them optional.
func listEpicStates(with client: ShortcutClient) async throws {
    let workflow = try await client.epicWorkflow.get()
    print("New epics start in: \(workflow.defaultEpicState.name)")

    for try await state in client.epicWorkflow.states.all(order: .ascending(.position)) {
        let type: String

        switch state.type {
        case .unstarted: type = "not started"
        case .started: type = "in progress"
        case .done: type = "done"
        case .unknown(let value): type = value
        }

        print("\(state.name)  (\(type))")
    }
}

/// `.full` returns an `Epic.State.Full`, which has the position, the description and the dates as well. Only `color` is
/// optional, because the API allows null there.
func printStatePositions(with client: ShortcutClient) async throws {
    for try await state in client.epicWorkflow.states.all(.full, order: .ascending(.position)) {
        print("\(state.position). \(state.name)  \(state.color ?? "no colour")")
    }
}

/// One page at a time, for when you decide when the next page is fetched. A later page takes only the shape, because
/// the cursor already stands for the first page's limit and order.
func statesOnePageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.epicWorkflow.states.list(limit: 5, order: .ascending(.position))

    while true {
        for state in page.items {
            print(state.name)
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.epicWorkflow.states.list(after: cursor)
    }
}
