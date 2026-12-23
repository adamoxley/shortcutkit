extension Epic {
    /// One condition of an epic search, such as `.owner(member)` or `.progress(.started)`. Pass them to
    /// ``Epics/search(_:limit:)``. The filters combine with AND.
    ///
    /// ```swift
    /// let page = try await client.epics.search(.owner(member), .progress(.started))
    /// ```
    ///
    /// Besides `text`, `words` and `not`, which every search filter has, an epic search accepts the operators Shortcut's
    /// [search operators](https://www.shortcut.com/help/fields-and-features/search-operators) article gives epics:
    /// `id`, `state`, `progress`, `has`, `team`, `label`, `objective`, `owner`, `requester`, `title`, `description`, `comment`,
    /// `created`, `updated`, `started`, `completed`, `due`, `is:archived` and `is:overdue`. See ``SearchOperators`` and
    /// ``SearchFlags`` for what each does.
    @SearchFilters(
        .id, .state(.epicStates), .progress([.unstarted, .started, .done]), .team, .label, .objective, .owner,
        .requester, .title, .description, .comment,
        .has([.owner, .team, .comment, .deadline, .label, .objective]),
        .created, .updated, .started, .completed, .due,
        flags: .archived, .overdue
    )
    public struct SearchFilter: Sendable, Hashable {}
}
