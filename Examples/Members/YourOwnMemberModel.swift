import Foundation
import ShortcutKit

/// A model of your own. It declares the fields it needs, and decodes them with the SDK's field enum, so what is asked
/// for and what is read sit in one type. The properties are not optional unless you make them so. It must have an
/// `id` of type `Member.ID`, which every request asks for.
struct MemberContact: FieldsModel {
    static var fields: Fields<Member.Field> {
        [.name, .emailAddress]
    }

    let id: Member.ID
    let name: String
    let emailAddress: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Member.Field.self)

        id = try container.decode(Member.ID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        emailAddress = try container.decodeIfPresent(String.self, forKey: .emailAddress)
    }
}

/// Pass the type where you would pass a shape. The request asks for `MemberContact.fields` and nothing else, and the
/// result is `MemberContact`.
func printContacts(with client: ShortcutClient) async throws {
    for try await contact in client.members.all(MemberContact.self, limit: 100, order: .ascending(.name)) {
        print("\(contact.name)  \(contact.emailAddress ?? "no email")")
    }
}

func contact(for id: Member.ID, with client: ShortcutClient) async throws -> MemberContact {
    try await client.members(id).get(MemberContact.self)
}
