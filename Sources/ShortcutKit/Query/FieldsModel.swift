/// A model that names the fields it needs and has an identity.
///
/// A resource's models conform to it, and so can a consumer's own. The operations read ``fields`` to build the
/// request, and decode the response into the model, so the fields asked for and the properties decoded sit in one
/// type. Decode by the resource's field enum, such as ``Member/Field``, so the keys are the API's own.
///
/// ```swift
/// struct MyMember: FieldsModel {
///     static var fields: Fields<Member.Field> { [.name, .isDisabled] }
///     let id: Member.ID
///     let name: String
///     let isDisabled: Bool
///     // decode with `container(keyedBy: Member.Field.self)`
/// }
///
/// let member = try await client.members(id).get(MyMember.self)
/// ```
///
/// A model must have an `id`, because every request asks for it and so every response carries it. The compiler holds
/// a conforming model to that, and its type says which resource it identifies (`Member.ID` for a member).
///
/// The compiler requires the `id` property but cannot check that your decoder reads it. If the model uses the
/// `Decodable` conformance Swift writes for it, with no default value on `id`, `id` is always read, and leaving it out
/// of a `CodingKeys` enum you wrote is a compile error. If you write `init(from:)` yourself, as the SDK's own models
/// do, reading `id` is up to you, so test it.
public protocol FieldsModel: Identifiable, Decodable, Sendable {
    /// The resource's field enum.
    associatedtype Field: QueryField

    /// The fields to request. They are the fields the model decodes.
    static var fields: Fields<Field> { get }
}
