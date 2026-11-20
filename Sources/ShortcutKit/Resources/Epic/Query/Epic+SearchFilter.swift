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
    /// `id`, `progress`, `team`, `label`, `owner`, `requester`, `title`, `description`, `comment`, `updated` and
    /// `is:archived`. See ``SearchOperators`` and ``SearchFlags`` for what each does.
    @SearchFilters(
        .id, .progress, .team, .label, .owner, .requester, .title, .description, .comment, .updated,
        flags: .archived
    )
    public struct SearchFilter: Sendable, Hashable {}
}
