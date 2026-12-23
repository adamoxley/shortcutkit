import Foundation
import ShortcutKit

/// Gets one member. `client.members(id)` names the member once, the way the path does, and `get` returns a
/// `Member.Full`. An id is its own type, so a `Member.ID` can't be passed where an `Epic.ID` is expected.
func showMember(_ id: Member.ID, with client: ShortcutClient) async throws {
    do {
        let member = try await client.members(id).get()  // Member.Full: every field available
        let joined = member.createdAt.formatted(date: .abbreviated, time: .omitted)

        print("\(member.name)  \(member.role.rawValue)  joined \(joined)")
    } catch ShortcutError.notFound {
        print("There is no such member.")
    }
}

/// Ids come from values you already have, such as a list or an epic's owner, so you rarely type one.
func showTheFirstOwner(of epicID: Epic.ID, with client: ShortcutClient) async throws {
    let epic = try await client.epics(epicID).get(.full)

    guard let owner = epic.owners.items.first else {
        print("No owner.")
        return
    }

    let member = try await client.members(owner.id).get()

    print(member.name)

    if let email = member.emailAddress {
        print(email)
    }
}
