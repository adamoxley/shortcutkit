extension Epic {
    /// One condition of an epic search, such as `.owner("adam")` or `.progress(.started)`. Pass them to
    /// ``Epics/search(_:limit:)``. The filters combine with AND.
    ///
    /// ```swift
    /// let page = try await client.epics.search(.owner("adam"), .progress(.started))
    /// ```
    ///
    /// Besides `text`, `not` and `raw`, which every search filter has, an epic search accepts the operators Shortcut's
    /// [search operators](https://www.shortcut.com/help/fields-and-features/search-operators) article gives epics:
    /// `id`, `state`, `progress`, `team`, `label`, `owner`, `requester`, `title`, `description`, `comment`, `updated`, `is:archived` and
    /// `is:overdue`. See ``SearchOperators`` and ``SearchFlags`` for what each does.
    @SearchFilters(
        .id, .state, .progress, .team, .label, .owner, .requester, .title, .description, .comment, .updated,
        flags: .archived, .overdue
    )
    public struct SearchFilter: Sendable, Hashable {}
}
