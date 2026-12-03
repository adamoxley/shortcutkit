import Foundation
import ShortcutKit

/// Changes a member's role. Only what you set is sent. The API accepts `.admin`, `.member` and `.observer`, and answers
/// 403 to a caller who is not an admin. A role the member already has is refused with `.validation`.
func makeObserver(_ id: Member.ID, with client: ShortcutClient) async throws -> Member.Full {
    try await client.members(id).update(with: .init(role: .set(.observer)))
}

/// Disables a member, or enables them again. Disabling a member takes them out of their teams, and enabling them again
/// does not put them back.
func disable(_ id: Member.ID, with client: ShortcutClient) async throws {
    _ = try await client.members(id).update(with: .init(disabled: .set(true)))
}
