/// Writes what a model needs to be a ``FieldsModel`` from its stored properties.
///
/// ```swift
/// @Model(Member.Field.self)
/// struct MemberContact {
///     let id: Member.ID
///     let name: String
///     let emailAddress: String?
/// }
/// ```
///
/// The macro writes `fields` from the property names, so a property that is not a case of the field enum does not
/// compile, and an `init(from:)` that decodes each property with the field enum as its keys.
@attached(member, names: named(fields), named(init))
@attached(extension, conformances: FieldsModel)
public macro Model<Field: QueryField>(_ field: Field.Type) = #externalMacro(module: "ShortcutKitMacros", type: "ModelMacro")
