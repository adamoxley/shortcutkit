import Foundation
import ShortcutKit

/// Gets one member. `client.members(id)` names the member once, the way the path does, and the shape you pass to `get`
/// decides what comes back. An id is its own type, so a `Member.ID` can't be passed where an `Epic.ID` is expected.
func showMember(_ id: Member.ID, with client: ShortcutClient) async throws {
    do {
        let slim = try await client.members(id).get()  // Member.Slim: id and name
        let full = try await client.members(id).get(.full)  // Member.Full: every field available

        let name = slim.name ?? "(unnamed)"
        let role = full.role?.rawValue ?? "unknown role"
        let joined = full.createdAt?.formatted(date: .abbreviated, time: .omitted) ?? "an unknown date"

        print("\(name)  \(role)  joined \(joined)")
    } catch ShortcutError.notFound {
        print("There is no such member.")
    }
}

/// Ids come from values you already have, such as a list or an epic's owner, so you rarely type one.
func showTheFirstOwner(of epicID: Epic.ID, with client: ShortcutClient) async throws {
    let epic = try await client.epics(epicID).get(.fields([.owners]))

    guard let owner = epic.owners?.items.first else {
        print("No owner.")
        return
    }

    let member = try await client.members(owner.id).get(.full)

    print("\(member.name ?? "(unnamed)") (\(member.emailAddress ?? "no email"))")
}

/// For a quick one-off, name the fields and only those are asked for, which keeps the response small. A property you
/// did not ask for reads as `nil`.
func isDisabled(_ id: Member.ID, with client: ShortcutClient) async throws -> Bool {
    let member = try await client.members(id).get(.fields([.isDisabled]))

    return member.isDisabled ?? false
}
