import Foundation

extension Epics {
    /// One page of the epics a search finds, as ``Epic/Slim`` values.
    ///
    /// ```swift
    /// let page = try await client.epics.search(.owner("adam"), .progress(.started))
    /// ```
    ///
    /// Options are as in ``search(_:_:limit:)``.
    public func search(_ filters: Epic.SearchFilter..., limit: Int? = nil) async throws -> Page<Epic.Slim> {
        try await search(filters, .slim, limit: limit)
    }

    /// One page of the epics a search finds, as ``Epic/Slim`` values, from filters you keep in an array.
    public func search(_ filters: [Epic.SearchFilter], limit: Int? = nil) async throws -> Page<Epic.Slim> {
        try await search(filters, .slim, limit: limit)
    }

    /// One page of the epics a search finds, the first or a later one.
    ///
    /// The query is sent on a first page only. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``search(after:_:)``, takes no filters or limit: its
    /// cursor already stands for them. The API has no ordering for a search.
    ///
    /// - Parameters:
    ///   - filters: What to find, combined with AND. No filters, or an invalid one, throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    ///   - shape: What to return for each epic, such as `.full`.
    ///   - limit: How many epics a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    /// - Returns: The epics on the page, and the cursor for the next page if there is one.
    public func search<Model>(
        _ filters: [Epic.SearchFilter],
        _ shape: Epic.Shape<Model>,
        limit: Int? = nil
    ) async throws -> Page<Model> where Model.ID == Epic.ID {
        try await client.perform(Self.firstSearchPage(filters, shape, limit: limit))
    }

    /// One page of the epics a search finds, as a model that declares its own fields.
    public func search<Model: FieldsModel>(
        _ filters: [Epic.SearchFilter],
        _ model: Model.Type,
        limit: Int? = nil
    ) async throws -> Page<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
        try await search(filters, FieldShape<Model, Epic.Field>(model), limit: limit)
    }

    /// The page of ``Epic/Slim`` values that follows one page of a search.
    public func search(after cursor: String) async throws -> Page<Epic.Slim> {
        try await search(after: cursor, .slim)
    }

    /// The page of a search that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - shape: What to return for each epic. Use the shape the first page used.
    public func search<Model>(after cursor: String, _ shape: Epic.Shape<Model>) async throws -> Page<Model>
    where Model.ID == Epic.ID {
        let first: PageRequest<Model> = PageRequest(
            path: "/epics/search", parameters: [], fields: shape.fields.queryItem)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// The page of a search that follows one, as a model that declares its own fields.
    public func search<Model: FieldsModel>(after cursor: String, _ model: Model.Type) async throws -> Page<Model>
    where Model.Field == Epic.Field, Model.ID == Epic.ID {
        try await search(after: cursor, FieldShape<Model, Epic.Field>(model))
    }

    /// Every epic a search finds, as ``Epic/Slim`` values. Options are as in ``all(matching:_:limit:)``.
    public func all(matching filters: [Epic.SearchFilter], limit: Int? = nil) -> PageSequence<Epic.Slim> {
        all(matching: filters, .slim, limit: limit)
    }

    /// Every epic a search finds, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The filters and limit apply to the first request and the pages after it follow
    /// by cursor. No filters, an invalid filter or a limit outside 1 to 100 makes the sequence throw
    /// ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent. Results are
    /// ranked by relevance with no ordering to choose, so the sequence does not promise to be the complete list.
    public func all<Model>(
        matching filters: [Epic.SearchFilter],
        _ shape: Epic.Shape<Model>,
        limit: Int? = nil
    ) -> PageSequence<Model> where Model.ID == Epic.ID {
        do {
            return PageSequence(request: try Self.firstSearchPage(filters, shape, limit: limit), client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// Every epic a search finds, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        matching filters: [Epic.SearchFilter],
        _ model: Model.Type,
        limit: Int? = nil
    ) -> PageSequence<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
        all(matching: filters, FieldShape<Model, Epic.Field>(model), limit: limit)
    }

    static func firstSearchPage<Model>(
        _ filters: [Epic.SearchFilter],
        _ shape: Epic.Shape<Model>,
        limit: Int?
    ) throws -> PageRequest<Model> where Model.ID == Epic.ID {
        try .search(path: "/epics/search", filters: filters, limit: limit, fields: shape.fields.queryItem)
    }
}
