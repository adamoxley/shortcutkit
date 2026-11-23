import Foundation
import ShortcutKit

// A create is one `Epic.Create` value. Only the name is needed, and a field you leave out is not sent. The new epic
// comes back as an `Epic.Full`.

/// Creates an epic with just a name.
func createAnEpic(named name: String, with client: ShortcutClient) async throws -> Epic.Full {
    try await client.epics.create(.init(name: name))
}

/// Creates an epic with an owner, a deadline and the objective it belongs to. A name outside 1 to 256 characters
/// throws `.validation` before anything is sent.
func createAPlannedEpic(
    named name: String,
    ownedBy owner: Member.ID,
    in objective: Objective.ID,
    due deadline: Date,
    with client: ShortcutClient
) async throws -> Epic.Full {
    try await client.epics.create(
        .init(name: name, deadline: deadline, objectiveIDs: [objective], ownerIDs: [owner]),
        .full
    )
}

/// Creates 1 to 100 epics in one call. They come back as the API answers, a `Page` of the new epics, and the request asks
/// for a page big enough to hold them all, so `nextCursor` is `nil`. A count outside 1 to 100 throws `.validation`
/// before anything is sent, and an epic over a limit is named by its place, such as `epics[2].name`.
func createSeveralEpics(named names: [String], with client: ShortcutClient) async throws -> [Epic.Full] {
    let page = try await client.epics.create(names.map { Epic.Create(name: $0) })

    return page.items
}

/// Deletes an epic. A missing one throws `.notFound`.
func deleteAnEpic(_ id: Epic.ID, with client: ShortcutClient) async throws {
    try await client.epics(id).delete()
}
