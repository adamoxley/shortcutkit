extension Iteration {
    /// A filter of an iteration search: words to find, or one of the operators it accepts. Pass them to
    /// ``Iterations/search(_:limit:)``. The filters combine with AND.
    ///
    /// ```swift
    /// let page = try await client.iterations.search(.title("sprint"), .team(team.id))
    /// ```
    ///
    /// Besides `text`, `words` and `not`, which every search filter has, an iteration search accepts the operators
    /// Shortcut's [search operators](https://www.shortcut.com/help/fields-and-features/search-operators) article gives
    /// iterations: `id`, `team`, `has:team`, `title`, `created` and `updated`. See ``SearchOperators`` for what each
    /// does.
    @SearchFilters(.id, .team, .has([.team]), .title, .created, .updated)
    public struct SearchFilter: Sendable, Hashable {}
}
