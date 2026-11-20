/// Writes an update's `init` and the function that sends only the fields that changed.
///
/// ```swift
/// extension Iteration {
///     @UpdateFields
///     public struct Update: Sendable {
///         public var name: Mutation<String>
///         public var endDate: Mutation<CalendarDay>
///         public var followerIDs: CollectionMutation<Member.ID>
///     }
/// }
/// ```
///
/// The `init` takes every property, and gives each a default of `.unchanged`, so only what you set is sent. The
/// function writes each property through ``UpdateBody`` under its name in snake_case, with `ID` and `IDs` endings
/// written as `_id` and `_ids`: `followerIDs` is `follower_ids`. A property whose key is not its name in snake_case
/// cannot use the macro. The limits an update checks stay in the update itself.
@attached(member, names: named(init), named(write))
public macro UpdateFields() = #externalMacro(module: "ShortcutKitMacros", type: "UpdateFieldsMacro")

/// Writes a create body's `init` and the `CodingKeys` that name each field as the API does.
///
/// ```swift
/// extension Iteration {
///     public struct Create: Encodable, Sendable {
///         public var name: String
///         public var description: String?
///     }
/// }
/// ```
///
/// The `init` takes every property. A property of an optional type defaults to `nil`, so a field left out is left out
/// of the request, and any other property is required. The keys are the names in snake_case, with `ID` and `IDs`
/// endings written as `_id` and `_ids`. A property whose key is not its name in snake_case cannot use the macro.
@attached(member, names: named(init), named(CodingKeys))
public macro CreateFields() = #externalMacro(module: "ShortcutKitMacros", type: "CreateFieldsMacro")

/// Names the key a property is sent under, when it is not the property's name in snake_case.
///
/// ```swift
/// @CreateFields
/// public struct Assignment: Encodable, Sendable {
///     @Key("field_id") public var field: CustomField.ID
///     @Key("value_id") public var value: CustomFieldValue.ID
/// }
/// ```
///
/// It writes nothing itself: `@CreateFields` and `@UpdateFields` read it. The key is the API's name for the field,
/// written as a string literal.
@attached(peer)
public macro Key(_ name: String) = #externalMacro(module: "ShortcutKitMacros", type: "KeyMacro")
