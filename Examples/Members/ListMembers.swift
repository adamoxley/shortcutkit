import Foundation
import ShortcutKit

/// Prints every member's name. With no shape given, a member is a `Member.Slim`: an id, a name and the member's address in the API.
/// None of them is optional.
func listMemberNames(with client: ShortcutClient) async throws {
    for try await member in client.members.all(order: .ascending(.name)) {
        print(member.name)
    }
}

/// Lists members with every field available, including members who have been disabled.
func listMembersWithDetails(with client: ShortcutClient) async throws {
    let members = client.members.all(.full, limit: 100, order: .descending(.name), disabled: .include)

    for try await member in members {
        let state = member.isDisabled ? "disabled" : "active"

        let email = member.emailAddress ?? "no email"

        print("\(member.name)  @\(member.mentionName)  \(member.role.rawValue)  \(state)  \(email)")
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
