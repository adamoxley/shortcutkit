import Foundation

extension Docs {
    /// One page of the docs whose title matches a search, as ``Doc/Summary`` values. Options are as in
    /// ``search(_:_:archived:createdByMe:followedByMe:limit:)``.
    public func search(
        _ query: String,
        archived: Bool? = nil,
        createdByMe: Bool? = nil,
        followedByMe: Bool? = nil,
        limit: Int? = nil
    ) async throws -> Page<Doc.Summary> {
        try await search(
            query, .summary, archived: archived, createdByMe: createdByMe, followedByMe: followedByMe, limit: limit)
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
    ///   - shape: What to return for each doc, such as `.full`.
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

    /// The page of ``Doc/Summary`` values that follows one page of a search.
    public func search(after cursor: String) async throws -> Page<Doc.Summary> {
        try await search(after: cursor, .summary)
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

    /// Every doc a search finds, as ``Doc/Summary`` values, fetched a page at a time as the sequence is read.
    public func searchAll(
        _ query: String,
        archived: Bool? = nil,
        createdByMe: Bool? = nil,
        followedByMe: Bool? = nil,
        limit: Int? = nil
    ) -> PageSequence<Doc.Summary> {
        searchAll(
            query, .summary, archived: archived, createdByMe: createdByMe, followedByMe: followedByMe, limit: limit)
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
