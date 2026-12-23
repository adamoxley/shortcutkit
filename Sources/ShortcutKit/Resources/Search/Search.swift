import Foundation

extension ShortcutClient {
    /// Operations on the workspace search, which finds epics, stories, iterations, objectives and docs with one query.
    ///
    /// ```swift
    /// let page = try await client.search.list("onboarding")
    /// ```
    public var search: Search {
        Search(client: self)
    }
}

/// Search across epics, stories, iterations, objectives and docs, reached through ``ShortcutClient/search``.
///
/// One query returns one combined list. Each result is a ``Search/Result`` that holds the entity as its `Full` model,
/// as the API answers, and the API takes no `fields` filter here. Use the per-resource searches, such as
/// ``Epics/search(_:limit:)``, to filter by field or to get fewer fields.
///
/// The query is the same text the Shortcut search box takes, operators included, such as `is:epic owner:adam`. See the
/// Shortcut help centre article on search operators.
///
/// To search one kind of entity, pass `types`. Putting `is:objective` in the query does not scope it: the API ignores
/// that term and finds nothing on its own. Docs are matched on their title only. An operator
/// alone finds no docs, and an operator next to a word is dropped, so the docs found are the ones the word finds. To
/// narrow docs, use ``Docs/search(_:limit:)``. The operators, and what the API does with one it does not support, are
/// described at ``SearchOperators``.
public struct Search: Sendable {
    let client: ShortcutClient

    /// One page of the results of a query, as ``Result`` values.
    ///
    /// The query is sent on a first page only. The API rejects a request that sends a cursor together with any other
    /// parameter, so a later page, asked for with ``list(after:)``, takes no query, types or limit: its cursor already
    /// stands for them. Results come grouped by type and ranked by relevance, with no ordering to choose.
    ///
    /// - Parameters:
    ///   - query: What to find. An empty query throws ``ShortcutError/validation(fields:response:)`` before anything is
    ///     sent.
    ///   - types: Which kinds of entity to search. Every kind is searched when `nil`. An empty list throws
    ///     ``ShortcutError/validation(fields:response:)``. The API leaves docs out of a workspace that doesn't have
    ///     them.
    ///   - limit: How many results a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    /// - Returns: The results on the page, and the cursor for the next page if there is one.
    public func list(
        _ query: String,
        in types: [EntityType]? = nil,
        limit: Int? = nil
    ) async throws -> Page<Result> {
        try await client.perform(try Self.firstPage(query, in: types, limit: limit))
    }

    /// The page of results that follows one.
    ///
    /// - Parameter cursor: The ``Page/nextCursor`` of the previous page.
    public func list(after cursor: String) async throws -> Page<Result> {
        let first: PageRequest<Result> = PageRequest(path: "/search", parameters: [], fields: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Every result of a query, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The query, types and limit apply to the first request and the pages after it
    /// follow by cursor. An empty query, an empty list of types or a limit outside 1 to 100 makes the sequence throw
    /// ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent. Results are
    /// ranked by relevance, so the sequence does not promise to be the complete list.
    public func all(
        _ query: String,
        in types: [EntityType]? = nil,
        limit: Int? = nil
    ) -> PageSequence<Result> {
        do {
            return PageSequence(request: try Self.firstPage(query, in: types, limit: limit), client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    static func firstPage(
        _ query: String,
        in types: [EntityType]?,
        limit: Int?
    ) throws -> PageRequest<Result> {
        var violations: [ShortcutError.Field] = []

        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            violations.append(.init(name: "query", reason: "must not be empty"))
        }

        if let types, types.isEmpty {
            violations.append(.init(name: "entity_types", reason: "must name at least one type"))
        }

        var limitItem: URLQueryItem?

        if let limit {
            do {
                limitItem = try Limit(limit).queryItem
            } catch ShortcutError.validation(let fields, _) {
                violations += fields ?? []
            }
        }

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        var parameters = [URLQueryItem(name: "query", value: query)]

        if let types {
            var seen = Set<EntityType>()
            let names = types.filter { seen.insert($0).inserted }.map(\.rawValue).joined(separator: ",")
            parameters.append(URLQueryItem(name: "entity_types", value: names))
        }

        if let limitItem {
            parameters.append(limitItem)
        }

        return PageRequest(path: "/search", parameters: parameters, fields: nil)
    }
}
