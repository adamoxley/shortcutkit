extension Iteration {
    /// One condition of an iteration search. Pass them to ``Iterations/search(_:limit:)``. The filters combine with
    /// AND.
    ///
    /// ```swift
    /// let page = try await client.iterations.search(.text("sprint"), .not(.text("draft")))
    /// ```
    ///
    /// An iteration search has the three filters every search has, `text`, `not` and `raw`, and no operators of its own
    /// yet. Shortcut documents `title:` and `team:` for iterations, and none of the operators the SDK types so far, such
    /// as `owner` and `progress`, so none is offered here.
    @SearchFilters()
    public struct SearchFilter: Sendable, Hashable {}
}
