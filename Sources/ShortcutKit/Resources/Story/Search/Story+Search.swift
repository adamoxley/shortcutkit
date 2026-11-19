import Foundation

extension Story {
    /// A story search, described as typed filters and sent later. Building one sends nothing.
    ///
    /// ```swift
    /// let search = Story.Search(.owner("adam"), .progress(.started))
    /// let page = try await client.stories.search(search)
    /// ```
    ///
    /// The filters combine with AND, so one search cannot ask for "started or recently completed". Run two searches
    /// and combine what they return.
    public struct Search: Sendable, Hashable {
        /// The filters, in the order they join the query.
        public let filters: [Filter]

        /// A search of stories that match every filter.
        public init(_ filters: Filter...) {
            self.init(filters)
        }

        /// A search of stories that match every filter.
        public init(_ filters: [Filter]) {
            self.filters = filters
        }

        /// This search with one more filter. The search it is called on is unchanged.
        public func and(_ filter: Filter) -> Self {
            Self(filters + [filter])
        }

        /// The `query` the API receives: the filters' operators, joined by a space.
        var query: String {
            filters.map(\.text).joined(separator: " ")
        }

        /// A search with no filters, and a filter that is invalid, are both reported before anything is sent.
        func violations() -> [ShortcutError.Field] {
            guard !filters.isEmpty else {
                return [.init(name: "query", reason: "a search needs at least one filter")]
            }

            return filters.enumerated().flatMap { index, filter in filter.violations(at: index) }
        }
    }
}
