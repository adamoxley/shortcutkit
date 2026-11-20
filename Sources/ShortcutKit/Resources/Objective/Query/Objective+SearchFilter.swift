extension Objective {
    /// One condition of an objective search. Pass them to ``Objectives/search(_:limit:)``. The filters combine with
    /// AND.
    ///
    /// ```swift
    /// let page = try await client.objectives.search(.title("activation"), .not(.archived))
    /// ```
    ///
    /// Besides `text`, `not` and `raw`, which every search filter has, an objective search accepts the operators
    /// Shortcut's [search operators](https://www.shortcut.com/help/fields-and-features/search-operators) article gives
    /// objectives: `id`, `title`, `description` and `is:archived`. In the Shortcut web app, `owner:` finds no
    /// objectives. See ``SearchOperators`` and ``SearchFlags`` for what each does.
    @SearchFilters(.id, .title, .description, flags: .archived)
    public struct SearchFilter: Sendable, Hashable {}
}
