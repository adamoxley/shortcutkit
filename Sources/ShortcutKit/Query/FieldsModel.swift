/// A model that names the fields it needs.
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
/// `id` is always requested, so a model may declare it or leave it out.
public protocol FieldsModel: Decodable, Sendable {
    /// The resource's field enum.
    associatedtype Field: QueryField

    /// The fields to request. They are the fields the model decodes.
    static var fields: Fields<Field> { get }
}
