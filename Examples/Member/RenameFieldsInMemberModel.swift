import Foundation
import ShortcutKit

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

        print("\(card.fullName) @\(card.handle)  \(card.contactAddress ?? "no email")\(status)")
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
