import Foundation
import ShortcutKit

/// Prints the states an epic can be in, in workflow order. The workflow belongs to the workspace, not to any one epic.
func listEpicStates(with client: ShortcutClient) async throws {
    let workflow = try await client.epics.workflow()
    print("New epics start in: \(workflow.defaultState?.name ?? "no default")")

    for state in try await client.epics.states(fields: [.name, .position, .kind], order: .ascending(.position)).items {
        let kind: String

        switch state.kind {
        case .unstarted?: kind = "not started"
        case .started?: kind = "in progress"
        case .done?: kind = "done"
        case .unknown(let value)?: kind = value
        case nil: kind = "no kind"
        }

        print("\(state.position ?? 0). \(state.name ?? "(unnamed)")  (\(kind))")
    }
}
