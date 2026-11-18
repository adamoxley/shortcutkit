/// A model that names the fields it needs and has an identity.
///
/// A resource's models conform to it, and so can a consumer's own. The operations read ``fields`` to build the
/// request, and decode the response into the model, so the fields asked for and the properties decoded sit in one
/// type. Decode with the resource's field descriptors, such as ``Member/Field``, so the names and types are the API's
/// own. The `@Entity` macro writes `fields` and the decoding from the properties.
///
/// ```swift
/// struct MyMember: FieldsModel {
///     static var fields: Fields<Member.Field> { Fields(Member.Field.name, Member.Field.disabled) }
///
///     let id: Member.ID
///     let name: String
///     let disabled: Bool
///
///     init(from decoder: any Decoder) throws {
///         let container = try FieldContainer<Member.Field>(decoder)
///
///         id = try container.decode(Member.Field.id)
///         name = try container.decode(Member.Field.name)
///         disabled = try container.decode(Member.Field.disabled)
///     }
/// }
///
/// let member = try await client.members(id).get(MyMember.self)
/// ```
///
/// A model must have an `id`, because every request asks for it and so every response carries it. The compiler holds
/// a conforming model to that, and its type says which resource it identifies (`Member.ID` for a member).
///
/// The compiler requires the `id` property but cannot check that your decoder reads it. With `@Entity`, `id` is always
/// read. If you write `init(from:)` yourself, as above, reading `id` is up to you, so test it.
public protocol FieldsModel: Identifiable, Decodable, Sendable {
    /// The resource's fields, such as ``Member/Field``.
    associatedtype Field: FieldNamespace

    /// The fields to request. They are the fields the model decodes.
    static var fields: Fields<Field> { get }
}
