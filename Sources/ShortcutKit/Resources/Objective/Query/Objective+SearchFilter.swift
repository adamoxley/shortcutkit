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
    /// objectives: `id`, `title`, `description` and `is:archived`, and the four date operators `created`, `updated`,
    /// `started` and `completed`. See ``SearchOperators`` and ``SearchFlags`` for what each does.
    ///
    /// `started` and `completed` search an objective's Start Date and Target Date as the Shortcut web app shows them,
    /// which are `startedAtOverride` and `completedAtOverride`. The API accepts `owner`, `team`, `state`, `has:` and
    /// `due` for objectives and matches nothing, so none is offered.
    @SearchFilters(.id, .title, .description, .created, .updated, .started, .completed, flags: .archived)
    public struct SearchFilter: Sendable, Hashable {}
}
