import Foundation

extension Iterations {
    /// One page of the iterations a search finds, as ``Iteration/Slim`` values.
    ///
    /// ```swift
    /// let page = try await client.iterations.search(.text("onboarding"), .not(.text("draft")))
    /// ```
    ///
    /// Options are as in ``search(_:_:limit:)``.
    public func search(_ filters: Iteration.SearchFilter..., limit: Int? = nil) async throws -> Page<Iteration.Slim> {
        try await search(filters, .slim, limit: limit)
    }

    /// One page of the iterations a search finds, as ``Iteration/Slim`` values, from filters you keep in an array.
    public func search(_ filters: [Iteration.SearchFilter], limit: Int? = nil) async throws -> Page<Iteration.Slim> {
        try await search(filters, .slim, limit: limit)
    }

    /// One page of the iterations a search finds, the first or a later one.
    ///
    /// The query is sent on a first page only. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``search(after:_:)``, takes no filters or limit: its
    /// cursor already stands for them. The API has no ordering for a search.
    ///
    /// - Parameters:
    ///   - filters: What to find, combined with AND. No filters, or an invalid one, throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    ///   - shape: What to return for each iteration, such as `.full`.
    ///   - limit: How many iterations a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    /// - Returns: The iterations on the page, and the cursor for the next page if there is one.
    public func search<Model>(
        _ filters: [Iteration.SearchFilter],
        _ shape: Iteration.Shape<Model>,
        limit: Int? = nil
    ) async throws -> Page<Model> where Model.ID == Iteration.ID {
        try await client.perform(Self.firstSearchPage(filters, shape, limit: limit))
    }

    /// One page of the iterations a search finds, as a model that declares its own fields.
    public func search<Model: FieldsModel>(
        _ filters: [Iteration.SearchFilter],
        _ model: Model.Type,
        limit: Int? = nil
    ) async throws -> Page<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
        try await search(filters, FieldShape<Model, Iteration.Field>(model), limit: limit)
    }

    /// The page of ``Iteration/Slim`` values that follows one page of a search.
    public func search(after cursor: String) async throws -> Page<Iteration.Slim> {
        try await search(after: cursor, .slim)
    }

    /// The page of a search that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - shape: What to return for each iteration. Use the shape the first page used.
    public func search<Model>(after cursor: String, _ shape: Iteration.Shape<Model>) async throws -> Page<Model>
    where Model.ID == Iteration.ID {
        let first: PageRequest<Model> = PageRequest(
            path: "/iterations/search", parameters: [], fields: shape.fields.queryItem)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// The page of a search that follows one, as a model that declares its own fields.
    public func search<Model: FieldsModel>(after cursor: String, _ model: Model.Type) async throws -> Page<Model>
    where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
        try await search(after: cursor, FieldShape<Model, Iteration.Field>(model))
    }

    /// Every iteration a search finds, as ``Iteration/Slim`` values. Options are as in ``all(matching:_:limit:)``.
    public func all(matching filters: [Iteration.SearchFilter], limit: Int? = nil) -> PageSequence<Iteration.Slim> {
        all(matching: filters, .slim, limit: limit)
    }

    /// Every iteration a search finds, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The filters and limit apply to the first request and the pages after it follow
    /// by cursor. No filters, an invalid filter or a limit outside 1 to 100 makes the sequence throw
    /// ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent. Results are
    /// ranked by relevance with no ordering to choose, so the sequence does not promise to be the complete list.
    public func all<Model>(
        matching filters: [Iteration.SearchFilter],
        _ shape: Iteration.Shape<Model>,
        limit: Int? = nil
    ) -> PageSequence<Model> where Model.ID == Iteration.ID {
        do {
            return PageSequence(request: try Self.firstSearchPage(filters, shape, limit: limit), client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// Every iteration a search finds, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        matching filters: [Iteration.SearchFilter],
        _ model: Model.Type,
        limit: Int? = nil
    ) -> PageSequence<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
        all(matching: filters, FieldShape<Model, Iteration.Field>(model), limit: limit)
    }

    static func firstSearchPage<Model>(
        _ filters: [Iteration.SearchFilter],
        _ shape: Iteration.Shape<Model>,
        limit: Int?
    ) throws -> PageRequest<Model> where Model.ID == Iteration.ID {
        try .search(path: "/iterations/search", filters: filters, limit: limit, fields: shape.fields.queryItem)
    }
}
