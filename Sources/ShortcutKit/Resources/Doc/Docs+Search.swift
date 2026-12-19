import Foundation

extension Docs {
    /// One page of the docs whose title matches a search, as ``Doc/Full`` values. Options are as in
    /// ``search(_:_:archived:createdByMe:followedByMe:limit:)``.
    public func search(
        _ query: String,
        archived: Bool? = nil,
        createdByMe: Bool? = nil,
        followedByMe: Bool? = nil,
        limit: Int? = nil
    ) async throws -> Page<Doc.Full> {
        try await search(
            query, .full, archived: archived, createdByMe: createdByMe, followedByMe: followedByMe, limit: limit)
    }

    /// One page of the docs whose title matches a search, the first or a later one.
    ///
    /// The API matches the query against doc titles and supports fuzzy matching. The query and the flags are sent on a
    /// first page only. The API rejects a request that sends a cursor together with any other parameter but `fields`,
    /// so a later page, asked for with ``search(after:_:)``, takes no query, flags or limit: its cursor already stands
    /// for them.
    ///
    /// - Parameters:
    ///   - query: The text to match against doc titles. An empty query throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    ///   - shape: What to return for each doc.
    ///   - archived: `true` to find archived docs, `false` to find the others. Both are found when `nil`.
    ///   - createdByMe: `true` to find the docs the current member created, `false` to find the others.
    ///   - followedByMe: `true` to find the docs the current member follows, `false` to find the others.
    ///   - limit: How many docs a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public func search<Model>(
        _ query: String,
        _ shape: Doc.Shape<Model>,
        archived: Bool? = nil,
        createdByMe: Bool? = nil,
        followedByMe: Bool? = nil,
        limit: Int? = nil
    ) async throws -> Page<Model> where Model.ID == Doc.ID {
        try await client.perform(
            try firstSearchPage(
                query, shape, archived: archived, createdByMe: createdByMe, followedByMe: followedByMe, limit: limit))
    }

    /// The page of ``Doc/Full`` values that follows one page of a search.
    public func search(after cursor: String) async throws -> Page<Doc.Full> {
        try await search(after: cursor, .full)
    }

    /// The page of a search that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - shape: What to return for each doc. Use the shape the first page used.
    public func search<Model>(after cursor: String, _ shape: Doc.Shape<Model>) async throws -> Page<Model>
    where Model.ID == Doc.ID {
        let first: PageRequest<Model> = PageRequest(
            path: "/documents/search", parameters: [], fields: shape.fields.queryItem)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Every doc a search finds, as ``Doc/Full`` values, fetched a page at a time as the sequence is read.
    public func searchAll(
        _ query: String,
        archived: Bool? = nil,
        createdByMe: Bool? = nil,
        followedByMe: Bool? = nil,
        limit: Int? = nil
    ) -> PageSequence<Doc.Full> {
        searchAll(
            query, .full, archived: archived, createdByMe: createdByMe, followedByMe: followedByMe, limit: limit)
    }

    /// Every doc a search finds, fetched a page at a time as the sequence is read.
    public func searchAll<Model>(
        _ query: String,
        _ shape: Doc.Shape<Model>,
        archived: Bool? = nil,
        createdByMe: Bool? = nil,
        followedByMe: Bool? = nil,
        limit: Int? = nil
    ) -> PageSequence<Model> where Model.ID == Doc.ID {
        do {
            let request: PageRequest<Model> = try firstSearchPage(
                query, shape, archived: archived, createdByMe: createdByMe, followedByMe: followedByMe, limit: limit)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// One page of the docs a search finds, as ``Doc/Full`` values.
    ///
    /// ```swift
    /// let page = try await client.docs.search(.words("runbook"), .not(.archived))
    /// ```
    ///
    /// Options are as in ``search(_:_:limit:)``.
    public func search(_ filters: Doc.SearchFilter..., limit: Int? = nil) async throws -> Page<Doc.Full> {
        try await search(filters, .full, limit: limit)
    }

    /// One page of the docs a search finds, as ``Doc/Full`` values, from filters you keep in an array.
    public func search(_ filters: [Doc.SearchFilter], limit: Int? = nil) async throws -> Page<Doc.Full> {
        try await search(filters, .full, limit: limit)
    }

    /// One page of the docs a search finds, the first or a later one.
    ///
    /// The filters and limit are sent on a first page only: a later page is asked for with ``search(after:_:)``.
    ///
    /// - Parameters:
    ///   - filters: What to find, combined with AND. A search with no words, a negated word, a flag both asked for and
    ///     negated, or an invalid filter throws ``ShortcutError/validation(fields:response:)`` before anything is sent.
    ///   - shape: What to return for each doc.
    ///   - limit: How many docs a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public func search<Model>(
        _ filters: [Doc.SearchFilter],
        _ shape: Doc.Shape<Model>,
        limit: Int? = nil
    ) async throws -> Page<Model> where Model.ID == Doc.ID {
        try await client.perform(try firstSearchPage(filters, shape, limit: limit))
    }

    /// Every doc a search finds, as ``Doc/Full`` values. Options are as in ``all(matching:_:limit:)``.
    public func all(matching filters: [Doc.SearchFilter], limit: Int? = nil) -> PageSequence<Doc.Full> {
        all(matching: filters, .full, limit: limit)
    }

    /// Every doc a search finds, fetched a page at a time as the sequence is read.
    ///
    /// A search that cannot be sent makes the sequence throw ``ShortcutError/validation(fields:response:)`` when it is
    /// first read, before anything is sent.
    public func all<Model>(
        matching filters: [Doc.SearchFilter],
        _ shape: Doc.Shape<Model>,
        limit: Int? = nil
    ) -> PageSequence<Model> where Model.ID == Doc.ID {
        do {
            return PageSequence(request: try firstSearchPage(filters, shape, limit: limit), client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    private func firstSearchPage<Model>(
        _ filters: [Doc.SearchFilter],
        _ shape: Doc.Shape<Model>,
        limit: Int?
    ) throws -> PageRequest<Model> where Model.ID == Doc.ID {
        let parameters = try Doc.SearchFilter.parameters(of: filters)

        return try firstSearchPage(
            parameters.query, shape, archived: parameters.archived, createdByMe: parameters.createdByMe,
            followedByMe: parameters.followedByMe, limit: limit)
    }

    // swiftlint:disable:next function_parameter_count
    private func firstSearchPage<Model>(
        _ query: String,
        _ shape: Doc.Shape<Model>,
        archived: Bool?,
        createdByMe: Bool?,
        followedByMe: Bool?,
        limit: Int?
    ) throws -> PageRequest<Model> where Model.ID == Doc.ID {
        guard !query.isEmpty else {
            throw ShortcutError.validation(
                fields: [.init(name: "query", reason: "must not be empty")], response: nil)
        }

        var parameters = [URLQueryItem(name: "query", value: query)]

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        for (name, flag) in [("archived", archived), ("created_by_me", createdByMe), ("followed_by_me", followedByMe)] {
            if let flag {
                parameters.append(URLQueryItem(name: name, value: flag ? "true" : "false"))
            }
        }

        return PageRequest(path: "/documents/search", parameters: parameters, fields: shape.fields.queryItem)
    }
}
