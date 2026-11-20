extension Story {
    /// One condition of a story search, such as `.owner("adam")` or `.progress(.started)`. Pass them to
    /// ``Stories/search(_:limit:)``. The filters combine with AND, so one search cannot ask for "started or recently
    /// completed": run two searches and combine what they return.
    ///
    /// ```swift
    /// let page = try await client.stories.search(.owner("adam"), .progress(.started), .not(.text("draft")))
    /// ```
    ///
    /// Besides `text`, `not` and `raw`, which every search filter has, a story search accepts the operators listed
    /// here. See ``SearchOperators`` for what each does.
    @SearchFilters(.owner, .progress, .completed)
    public struct SearchFilter: Sendable, Hashable {}
}
