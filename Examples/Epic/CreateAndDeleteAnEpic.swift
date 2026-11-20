import Foundation
import ShortcutKit

// A create is one `Epic.Create` value. Only the name is needed, and a field you leave out is not sent. The new epic
// comes back as an `Epic.Slim`, or in the shape you pass after the value, such as `.full`.

/// Creates an epic with just a name.
func createAnEpic(named name: String, with client: ShortcutClient) async throws -> Epic.Slim {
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

/// Deletes an epic. A missing one throws `.notFound`.
func deleteAnEpic(_ id: Epic.ID, with client: ShortcutClient) async throws {
    try await client.epics(id).delete()
}
