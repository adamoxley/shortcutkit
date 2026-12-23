import Foundation
import ShortcutKit

/// Updates up to 100 members in one call, each with their id and the fields to change. Only the fields you set are
/// sent, and the page that comes back holds the members updated who are not disabled. A role other than admin, member
/// or observer throws `.validation` before anything is sent, naming the member by their place in the list, such as
/// `members[1].role`. An id that is not a member throws `.validation` too, and none of the updates is applied.
func changeRoles(_ ids: (Member.ID, Member.ID), with client: ShortcutClient) async throws {
    let page = try await client.members.update([
        .init(id: ids.0, fields: .init(role: .set(.observer))),
        .init(id: ids.1, fields: .init(role: .set(.member))),
    ])

    for member in page.items {
        print("\(member.name)  \(member.role.rawValue)")
    }
}

/// Disabling a member takes them out of their teams, and enabling them again does not put them back. The page that
/// comes back leaves out the members just disabled, so it is the list of those who are still active, ready to show.
/// `disabled: .include` puts the disabled ones on the page too.
func disableSeveralMembers(_ ids: [Member.ID], with client: ShortcutClient) async throws -> [Member.Full] {
    let page = try await client.members.update(ids.map { .init(id: $0, fields: .init(disabled: .set(true))) })

    return page.items
}
