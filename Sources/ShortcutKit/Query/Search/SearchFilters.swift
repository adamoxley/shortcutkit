/// Writes the search filter of a resource: the operators it accepts, and the conformance to ``SearchFiltering``.
///
/// ```swift
/// extension Story {
///     @SearchFilters(.owner, .progress([.started, .done]), .completed)
///     public struct SearchFilter: Sendable, Hashable {}
/// }
///
/// let page = try await client.stories.search(.owner(member), .progress(.started))
/// ```
///
/// For each operator listed, the macro writes a static function of the same name, taking the operator's value type
/// from ``SearchOperators``. Each flag listed after `flags:` is written as a static property from ``SearchFlags``. The
/// `id` operator takes the resource's own identifier type. An operator that is not listed does not exist on the
/// filter, so searching a resource that does not accept it does not compile.
///
/// `progress` and `has` list the values the search accepts, `.progress([.unstarted, .started, .done])`, and the macro
/// writes a nested enum of just those, so a value the search does not accept does not compile. `state` names where the
/// states come from, `.state(.epicStates)`.
///
/// `parameters` lists the flags the API takes as a parameter of the request and not as a term of the query, such as
/// a doc's `archived`. They are written like a flag and listed in `fields` like one, and the search sends them as
/// parameters.
///
/// The macro also writes `Field`, what the search can narrow by, `Criterion`, one narrowing with its value, and
/// `fields`, so a program can ask a search what it accepts.
@attached(member, names: arbitrary)
@attached(extension, conformances: SearchFiltering)
public macro SearchFilters(
    _ operators: SearchOperatorName..., flags: SearchFlagName..., parameters: SearchTerm.Parameter...
) =
    #externalMacro(module: "ShortcutKitMacros", type: "SearchFiltersMacro")
