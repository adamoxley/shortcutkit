import Foundation
import ShortcutKit

/// A model of your own. `@Entity` reads its stored properties and writes what the SDK needs: the fields to ask for, and
/// a decoder that reads each one. A property is a field of the resource, so a name that isn't a `Member.Field` doesn't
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
        print(contact.name)

        if let emailAddress = contact.emailAddress {
            print("  \(emailAddress)")
        }
    }
}

func contact(for id: Member.ID, with client: ShortcutClient) async throws -> MemberContact {
    try await client.members(id).get(MemberContact.self)
}

// MARK: - Names of your own with @Key

/// A model whose properties have names of your own. `@Key` says which field of the member a property reads, so your
/// code can say `handle` where the API says `mention_name`. Without `@Key`, as in `MemberContact`, a property is named
/// after its field.
///
/// The argument is a field of `Member.Field`, not a string, so the compiler still checks two things:
///
/// - A field that doesn't exist doesn't compile. `@Key(Member.Field.nickname)` fails with "type 'Member.Field' has no
///   member 'nickname'".
/// - The property's type must be the field's type. `emailAddress` allows null, so `contactAddress` is a `String?`, and
///   declaring it as a `String`, or `handle` as an `Int`, doesn't compile.
///
/// `id` is always read from the field `id`, so it is never keyed.
@Entity(Member.Field.self)
struct MemberCard {
    let id: Member.ID
    @Key(Member.Field.name) let fullName: String
    @Key(Member.Field.mentionName) let handle: String
    @Key(Member.Field.emailAddress) let contactAddress: String?
    @Key(Member.Field.disabled) let isDisabled: Bool
}

/// The request asks for the API's names for the fields, `id,name,mention_name,email_address,disabled`, and nothing
/// else. The properties of your model are only what your code calls them.
func printCards(with client: ShortcutClient) async throws {
    for try await card in client.members.all(MemberCard.self, limit: 100, disabled: .include) {
        let status = card.isDisabled ? " (disabled)" : ""

        print("\(card.fullName) @\(card.handle)\(status)")

        if let contactAddress = card.contactAddress {
            print("  \(contactAddress)")
        }
    }
}

/// Keyed and plain properties can sit together. A property that has no `@Key` reads the field of its own name, and two
/// properties may read the same field: the field is asked for once.
@Entity(Member.Field.self)
struct MemberLabel {
    let id: Member.ID
    let name: String
    @Key(Member.Field.name) let displayName: String
    @Key(Member.Field.mentionName) let handle: String
}

func label(for id: Member.ID, with client: ShortcutClient) async throws -> MemberLabel {
    try await client.members(id).get(MemberLabel.self)
}
