/// Writes what a model needs to be a ``FieldsModel`` from its stored properties.
///
/// ```swift
/// @Entity(Member.Field.self)
/// struct MemberContact {
///     let id: Member.ID
///     let name: String
///     let emailAddress: String?
/// }
///
/// let contact = try await client.members(id).get(MemberContact.self)
/// ```
///
/// The macro writes `fields` from the property names, and an `init(from:)` that reads each property with the field
/// descriptor of the same name. A property that is not a field of the resource does not compile, and neither does one
/// whose type differs from the field's type: a field the API allows to be null is optional, so a property for it must
/// be optional too. A property that is optional for a field the API does not allow to be null is read as required. A
/// stored property with a default value, and a computed property, is not read.
///
/// A model must have an `id` property of the resource's identifier type.
@attached(member, names: named(fields), named(init))
@attached(extension, conformances: FieldsModel)
public macro Entity<Field: FieldNamespace>(_ field: Field.Type) =
    #externalMacro(module: "ShortcutKitMacros", type: "EntityMacro")
