import Foundation
import ShortcutKit

/// Prints every member's name. A member is a `Member.Full`, and only `emailAddress` can be missing.
func listMemberNames(with client: ShortcutClient) async throws {
    for try await member in client.members.all(order: .ascending(.name)) {
        print(member.name)
    }
}

/// Lists members with every field available, including members who have been disabled.
func listMembersWithDetails(with client: ShortcutClient) async throws {
    let members = client.members.all(limit: 100, order: .descending(.name), disabled: .include)

    for try await member in members {
        let state = member.disabled ? "disabled" : "active"

        print("\(member.name)  @\(member.mentionName)  \(member.role.rawValue)  \(state)")

        if let email = member.emailAddress {
            print("  \(email)")
        }
    }
}

/// One page at a time, for when you decide when the next page is fetched. A later page takes the cursor and no options,
/// because the cursor already stands for the first page's limit, order and filter.
func listMembersOnePageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.members.list(limit: 25, order: .ascending(.name))

    while true {
        for member in page.items {
            print(member.name)
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.members.list(after: cursor)
    }
}
