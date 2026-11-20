/// Writes the search filter of a resource: the operators it accepts, and the conformance to ``SearchFiltering``.
///
/// ```swift
/// extension Story {
///     @SearchFilters(.owner, .progress, .completed)
///     public struct SearchFilter: Sendable, Hashable {}
/// }
///
/// let page = try await client.stories.search(.owner("adam"), .progress(.started))
/// ```
///
/// For each operator listed, the macro writes a static function of the same name, taking the operator's value type
/// from ``SearchOperators``. Each flag listed after `flags:` is written as a static property from ``SearchFlags``. The
/// `id` operator takes the resource's own identifier type. An operator that is not listed does not exist on the
/// filter, so searching a resource that does not accept it does not compile. The listed names are also kept in
/// `operators`.
@attached(member, names: arbitrary)
@attached(extension, conformances: SearchFiltering)
public macro SearchFilters(_ operators: SearchOperatorName..., flags: SearchFlagName...) =
    #externalMacro(module: "ShortcutKitMacros", type: "SearchFiltersMacro")
