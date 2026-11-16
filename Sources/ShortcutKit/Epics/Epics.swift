import Foundation

extension ShortcutClient {
    /// Operations on epics.
    public var epics: Epics {
        Epics(client: self)
    }
}

/// Operations on epics, reached through ``ShortcutClient/epics``.
public struct Epics: Sendable {
    let client: ShortcutClient

    /// One page of epics, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter, so a later page, asked for with ``list(after:)``, takes no options: its cursor already stands for
    /// the first page's limit, order and filter.
    ///
    /// - Parameters:
    ///   - limit: How many epics a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the epics are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived epics are included. They are left out when `nil`.
    /// - Returns: The epics on the page, and the cursor for the next page if there is one.
    public func list(
        limit: Int? = nil,
        order: Epic.Order? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Epic.Summary> {
        try await client.perform(Self.firstPage(limit: limit, order: order, archived: archived))
    }

    /// The page of epics that follows one.
    ///
    /// - Parameter cursor: The ``Page/nextCursor`` of the previous page.
    public func list(after cursor: String) async throws -> Page<Epic.Summary> {
        try await client.perform(Self.firstPage(limit: nil, order: nil, archived: nil).next(cursor: cursor))
    }

    static func firstPage(
        limit: Int?,
        order: Epic.Order?,
        archived: Epic.ArchivedFilter?
    ) throws -> PageRequest<Epic.Summary> {
        var parameters: [URLQueryItem] = []

        if let limit {
            guard (1...100).contains(limit) else {
                throw ShortcutError.validation(
                    fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                    response: nil
                )
            }

            parameters.append(URLQueryItem(name: "limit", value: String(limit)))
        }

        if case .updatedAt(let direction) = order {
            parameters.append(URLQueryItem(name: "order_by", value: "updated_at"))
            parameters.append(URLQueryItem(name: "order_dir", value: direction.queryValue))
        }

        if let archived {
            parameters.append(URLQueryItem(name: "filter", value: archived.queryValue))
        }

        return PageRequest(path: "/epics", parameters: parameters)
    }
}
