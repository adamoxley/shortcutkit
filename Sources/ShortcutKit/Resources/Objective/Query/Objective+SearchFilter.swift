extension Objective {
    /// One condition of an objective search. Pass them to ``Objectives/search(_:limit:)``. The filters combine with
    /// AND.
    ///
    /// ```swift
    /// let page = try await client.objectives.search(.text("activation"), .not(.text("draft")))
    /// ```
    ///
    /// An objective search has the three filters every search has, `text`, `not` and `raw`, and no operators of its
    /// own yet. Shortcut documents `title:`, `description:` and `is:archived` for objectives, and none of the
    /// operators the SDK types so far, such as `owner` and `progress`, so none is offered here. In the Shortcut web
    /// app, `owner:` finds no objectives.
    @SearchFilters()
    public struct SearchFilter: Sendable, Hashable {}
}
