import Foundation
import ShortcutKit

// An update is one `Epic.Update` value. Every field starts as unchanged, so only the fields you set are sent. The
// updated epic comes back as an `Epic.Slim`, or in the shape you pass after `with:`, such as `.full`.

/// Changes the name and nothing else.
func rename(_ id: Epic.ID, to name: String, with client: ShortcutClient) async throws -> Epic.Slim {
    try await client.epics(id).update(with: .init(name: .set(name)))
}

/// Sets a deadline, and clears it again. Only a field the API can clear has a `clear`: a deadline does, and a name
/// doesn't, so `Epic.Update(name: .clear)` doesn't compile.
func setDeadline(_ id: Epic.ID, to date: Date, with client: ShortcutClient) async throws -> Epic.Slim {
    try await client.epics(id).update(with: .init(deadline: .set(date)))
}

func removeDeadline(from id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Slim {
    try await client.epics(id).update(with: .init(deadline: .clear))
}

/// Changes a list without replacing it: add one owner and remove another. A list can also be replaced as a whole with
/// `.replace(with:)`.
func changeOwners(
    of id: Epic.ID,
    adding added: Member.ID,
    removing removed: Member.ID,
    with client: ShortcutClient
) async throws -> Epic.Slim {
    try await client.epics(id).update(with: .init(owners: CollectionMutation(additions: [added], removals: [removed])))
}

/// Several fields in one request. A name outside 1 to 256 characters throws `.validation` before anything is sent.
func archive(_ id: Epic.ID, renamedTo name: String, with client: ShortcutClient) async throws -> Epic.Slim {
    try await client.epics(id).update(with: .init(archived: .set(true), name: .set(name)))
}

/// Gets the updated epic back in another shape, passed after `with:`. `.full` returns an `Epic.Full`, so the response
/// carries every field of the epic as it is after the change.
func renameAndReadBack(_ id: Epic.ID, to name: String, with client: ShortcutClient) async throws -> Epic.Full {
    try await client.epics(id).update(with: .init(name: .set(name)), .full)
}

/// Asks for only the fields you need after the change. The result is an `Epic.Selection`, so every property but `id`
/// is optional.
func setDeadlineAndReadItBack(_ id: Epic.ID, to date: Date, with client: ShortcutClient) async throws -> Date? {
    let epic = try await client.epics(id).update(with: .init(deadline: .set(date)), .fields([.deadline]))

    return epic.deadline
}
