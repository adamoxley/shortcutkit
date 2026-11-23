import Foundation
import ShortcutKit

/// Prints one epic's detail. `client.epics(id)` names the epic once, the way the path does, and an id is its own type,
/// so an `Epic.ID` can't be passed where a `Story.ID` is expected.
func showEpic(_ number: Int, with client: ShortcutClient) async throws {
    do {
        let epic = try await client.epics(Epic.ID(number)).get()  // Epic.Full: every field

        let deadline = epic.deadline?.formatted(date: .abbreviated, time: .omitted) ?? "none"
        let owners = epic.owners.items.map(\.name).joined(separator: ", ")
        let labels = epic.labels.items.compactMap(\.name).joined(separator: ", ")

        print("#\(epic.id)  \(epic.name)")
        print("state:     \(epic.epicState.name)")
        print("deadline:  \(deadline)")
        print("requester: \(epic.requester?.name ?? "none")")
        print("owners:    \(owners)")
        print("labels:    \(labels)")
        print("url:       \(epic.appURL.absoluteString)")
    } catch ShortcutError.notFound {
        print("There is no epic \(number).")
    }
}

/// Reads one field of the epic. To ask the API for only the fields you need, pass a model of your own.
func epicName(_ id: Epic.ID, with client: ShortcutClient) async throws -> String {
    try await client.epics(id).get().name
}

/// An epic's counts and points by state. The route takes no `fields`, so every property is there. The averages are
/// durations, and `nil` until the epic has a done story.
func epicProgress(of id: Epic.ID, with client: ShortcutClient) async throws -> Double {
    let stats = try await client.epics(id).stats()

    guard stats.numStoriesTotal > 0 else {
        return 0
    }

    if let cycle = stats.averageCycleTime {
        print("A done story took \(cycle) on average")
    }

    return Double(stats.numStoriesDone) / Double(stats.numStoriesTotal)
}
