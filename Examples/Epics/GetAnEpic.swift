import Foundation
import ShortcutKit

/// Prints one epic's detail. `client.epics(id)` names the epic once, the way the path does, and an id is its own type,
/// so an `Epic.ID` can't be passed where a `Story.ID` is expected.
func showEpic(_ number: Int, with client: ShortcutClient) async throws {
    do {
        let epic = try await client.epics(Epic.ID(number)).get(.full)  // Epic.Full: every field

        let deadline = epic.deadline?.formatted(date: .abbreviated, time: .omitted) ?? "none"
        let owners = epic.owners.items.map(\.name).joined(separator: ", ")
        let labels = epic.labels.items.compactMap(\.name).joined(separator: ", ")

        print("#\(epic.id)  \(epic.name)")
        print("state:     \(epic.state.name ?? "none")")
        print("deadline:  \(deadline)")
        print("requester: \(epic.requester?.name ?? "none")")
        print("owners:    \(owners)")
        print("labels:    \(labels)")
        print("url:       \(epic.appURL.absoluteString)")
    } catch ShortcutError.notFound {
        print("There is no epic \(number).")
    }
}

/// The smallest form, for when only the name is needed. With no shape, the result is an `Epic.Slim`: an id, a name, and the epic's
/// addresses on the web and in the API.
func epicName(_ id: Epic.ID, with client: ShortcutClient) async throws -> String {
    try await client.epics(id).get().name
}

/// For a quick one-off, name the fields. Every property of an `Epic.Selection` but `id` is optional, because the
/// compiler cannot know which fields you asked for.
func isArchived(_ id: Epic.ID, with client: ShortcutClient) async throws -> Bool {
    let epic = try await client.epics(id).get(.fields([.isArchived]))

    return epic.isArchived ?? false
}
