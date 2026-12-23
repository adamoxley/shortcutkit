extension Story {
    /// One condition of a story search, such as `.owner(member)` or `.progress(.started)`. Pass them to
    /// ``Stories/search(_:limit:)``. The filters combine with AND, so one search cannot ask for "started or recently
    /// completed": run two searches and combine what they return.
    ///
    /// ```swift
    /// let page = try await client.stories.search(.owner(member), .progress(.started), .not(.text("draft")))
    /// ```
    ///
    /// Besides `text`, `words` and `not`, which every search filter has, a story search accepts every operator in
    /// Shortcut's [search operators](https://www.shortcut.com/help/fields-and-features/search-operators) article, and
    /// the few its web app lists that the article does not. See ``SearchOperators`` and ``SearchFlags`` for what each
    /// does. `is:story` and `is:epic` are not offered, because they only mean something in a search across kinds.
    @SearchFilters(
        .id, .storyType, .estimate, .state(.workflowStates), .progress([.backlog, .unstarted, .started, .done]),
        .team, .label, .epic, .objective, .workflow, .iteration, .owner, .requester, .title, .description, .comment,
        .has([
            .owner, .team, .epic, .comment, .task, .label, .deadline, .attachment, .pullRequest, .branch, .commit,
            .iteration, .externalLink, .externalID,
        ]),
        .pullRequest, .branch, .commit, .externalLink,
        .externalID, .skillSet, .productArea, .technicalArea, .priority, .severity,
        .created, .updated, .completed, .moved, .started, .due,
        flags: .archived, .unestimated, .blocked, .blocker, .overdue
    )
    public struct SearchFilter: Sendable, Hashable {}
}
