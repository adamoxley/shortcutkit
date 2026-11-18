import Foundation
import ShortcutKit

/// The fields a list of members showed before shapes existed, as a model of the test's own, so the list tests ask for a
/// realistic set of fields.
struct MemberSummary: FieldsModel {
    static var fields: Fields<Member.Field> {
        [.name, .mentionName, .emailAddress, .role, .isDisabled]
    }

    let id: Member.ID
    let name: String
    let mentionName: String
    let emailAddress: String?
    let role: Member.Role
    let isDisabled: Bool

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Member.Field.self)

        id = try container.decode(Member.ID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        mentionName = try container.decode(String.self, forKey: .mentionName)
        emailAddress = try container.decodeIfPresent(String.self, forKey: .emailAddress)
        role = try container.decode(Member.Role.self, forKey: .role)
        isDisabled = try container.decode(Bool.self, forKey: .isDisabled)
    }
}
