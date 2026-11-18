import Foundation
import ShortcutKit

// The epic workflow belongs to the workspace, not to any one epic, so it is called on `client.epicWorkflow` and its
// states on `client.epicWorkflow.states`. The workflow has no slim form in the API, so with no shape given it returns an
// `Epic.Workflow.Full`, and `.fields([...])` gives an `Epic.Workflow.Selection`. A state returns an `Epic.State.Slim`
// when no shape is given, an `Epic.State.Full` for `.full`, an `Epic.State.Selection` for `.fields([...])`, or your own
// model when you pass its type.

/// Prints the states an epic can be in, in workflow order. With no shape given, a state is an `Epic.State.Slim`: an id,
/// a name and a kind, none of them optional.
func listEpicStates(with client: ShortcutClient) async throws {
    let workflow = try await client.epicWorkflow.get()
    print("New epics start in: \(workflow.defaultState.name)")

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

/// Asks for only the fields you need. The result is an `Epic.Workflow.Selection`, so every property but `id` is
/// optional.
func defaultStateName(with client: ShortcutClient) async throws -> String? {
    let workflow = try await client.epicWorkflow.get(.fields([.defaultState]))

    return workflow.defaultState?.name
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
