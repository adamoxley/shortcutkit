import Foundation
import ShortcutKit

/// The fields a list of members showed before shapes existed, as a model of the test's own, so the list tests ask for a
/// realistic set of fields.
@Entity(Member.Field.self)
struct MemberSummary {
    let id: Member.ID
    let name: String
    let mentionName: String
    let emailAddress: String?
    let role: Member.Role
    let isDisabled: Bool
}
