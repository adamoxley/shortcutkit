extension Epic {
    /// One condition of an epic search, such as `.owner("adam")` or `.progress(.started)`. Pass them to
    /// ``Epics/search(_:limit:)``. The filters combine with AND.
    ///
    /// ```swift
    /// let page = try await client.epics.search(.owner("adam"), .progress(.started))
    /// ```
    ///
    /// Besides `text`, `not` and `raw`, which every search filter has, an epic search accepts the operators listed
    /// here. See ``SearchOperators`` for what each does. Shortcut documents both for epics, and the SDK has not checked
    /// either against the live API.
    @SearchFilters(.owner, .progress)
    public struct SearchFilter: Sendable, Hashable {}
}
