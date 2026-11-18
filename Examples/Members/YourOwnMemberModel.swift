import Foundation
import ShortcutKit

/// A model of your own. `@Entity` reads its stored properties and writes what the SDK needs: the fields to ask for, and a
/// decoder that reads each one. A property is a field of the resource, so a name that isn't a `Member.Field` doesn't
/// compile. Its type is the field's type, so `emailAddress` is a `String?` because the API allows it to be null, and
/// declaring it as a `String` doesn't compile. It must have an `id` of type `Member.ID`, which every request asks for.
@Entity(Member.Field.self)
struct MemberContact {
    let id: Member.ID
    let name: String
    let emailAddress: String?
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
