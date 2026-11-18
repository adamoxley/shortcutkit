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
/// The macro writes `fields` from the property names, and an `init(from:)` that reads each property with the field enum
/// as its keys. A property that is not a case of the field enum does not compile. A property of an optional type is
/// read with `decodeIfPresent`, so it is `nil` when the API leaves it out or sends null, and any other property is read
/// with `decode`, so the decode throws ``ShortcutError/decoding(_:)`` when the field is missing. A stored property
/// with a default value, and a computed property, is not read.
///
/// A model must have an `id` property of the resource's identifier type.
@attached(member, names: named(fields), named(init))
@attached(extension, conformances: FieldsModel)
public macro Entity<Field: QueryField>(_ field: Field.Type) =
    #externalMacro(module: "ShortcutKitMacros", type: "EntityMacro")
