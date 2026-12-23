import Foundation

extension ShortcutClient {
    /// Operations on what the signed-in member viewed lately, newest first.
    ///
    /// ```swift
    /// let page = try await client.recentlyViewed.list(limit: 5)
    /// ```
    public var recentlyViewed: RecentlyViewed {
        RecentlyViewed(client: self)
    }
}

/// The signed-in member's recently viewed stories, epics, iterations, objectives and docs, reached through
/// ``ShortcutClient/recentlyViewed``.
///
/// The API lists the member's latest 50 views in the workspace, newest first, and leaves out an entity that has been
/// deleted or a doc the member can no longer read. Asking for some types only looks through the latest 250 views and
/// keeps up to 50 that match. The API takes no `fields` here, and each entity comes as its `Slim` model. A view can't
/// be recorded through the API: Shortcut's own clients record them.
public struct RecentlyViewed: Sendable {
    let client: ShortcutClient

    /// One page of the recently viewed entities, as ``Item`` values.
    ///
    /// The types and limit are sent on a first page only. The API rejects a request that sends a cursor together with
    /// any other parameter, so a later page, asked for with ``list(after:)``, takes neither.
    ///
    /// - Parameters:
    ///   - types: Which kinds of entity to include. Every kind is included when `nil`. An empty list throws
    ///     ``ShortcutError/validation(fields:response:)``. The API leaves docs out of a workspace that doesn't have
    ///     them.
    ///   - limit: How many items a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    /// - Returns: The items on the page, and the cursor for the next page if there is one.
    public func list(in types: [EntityType]? = nil, limit: Int? = nil) async throws -> Page<Item> {
        try await client.perform(try Self.firstPage(in: types, limit: limit))
    }

    /// The page of items that follows one.
    ///
    /// - Parameter cursor: The ``Page/nextCursor`` of the previous page.
    public func list(after cursor: String) async throws -> Page<Item> {
        let first: PageRequest<Item> = PageRequest(path: "/recently-viewed", parameters: [], fields: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Every recently viewed entity, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The types and limit apply to the first request and the pages after it follow by
    /// cursor. An empty list of types or a limit outside 1 to 100 makes the sequence throw
    /// ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    public func all(in types: [EntityType]? = nil, limit: Int? = nil) -> PageSequence<Item> {
        do {
            return PageSequence(request: try Self.firstPage(in: types, limit: limit), client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    static func firstPage(in types: [EntityType]?, limit: Int?) throws -> PageRequest<Item> {
        var violations: [ShortcutError.Field] = []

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

        var parameters: [URLQueryItem] = []

        if let types {
            var seen = Set<EntityType>()
            let names = types.filter { seen.insert($0).inserted }.map(\.rawValue).joined(separator: ",")
            parameters.append(URLQueryItem(name: "entity_types", value: names))
        }

        if let limitItem {
            parameters.append(limitItem)
        }

        return PageRequest(path: "/recently-viewed", parameters: parameters, fields: nil)
    }
}
