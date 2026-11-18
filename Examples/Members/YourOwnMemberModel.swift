import Foundation
import ShortcutKit

/// A model of your own. `@Entity` reads its stored properties and writes what the SDK needs: the fields to ask for, and a
/// decoder that reads each one. A property is a field of the resource, so a name that isn't a `Member.Field` doesn't
/// compile. An optional property reads `nil` when the API leaves the field out or sends null, and any other property
/// throws when the field is missing. It must have an `id` of type `Member.ID`, which every request asks for.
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
