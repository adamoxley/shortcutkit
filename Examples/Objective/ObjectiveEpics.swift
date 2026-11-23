import Foundation
import ShortcutKit

// An objective's epics are listed on `client.objectives(id).epics`. The API answers with the slim form of an epic
// here: an id, a name and the addresses on the web and in the API. Ask for other fields with a model of your own, or
// read an epic in full with `client.epics(id).get()`.

/// Prints the epics in an objective, a page at a time as the sequence is read.
func printEpics(in objective: Objective.ID, with client: ShortcutClient) async throws {
    for try await epic in client.objectives(objective).epics.all() {
        print("\(epic.name)  \(epic.appURL)")
    }
}

/// One page, with the oldest changes first and archived epics included. The total counts every epic, so it can show
/// "12 epics" without reading every page.
func firstEpics(in objective: Objective.ID, with client: ShortcutClient) async throws -> (shown: Int, total: Int?) {
    let page = try await client.objectives(objective).epics.list(
        limit: 10, order: .ascending(.updatedAt), archived: .include)

    return (page.items.count, page.total)
}
