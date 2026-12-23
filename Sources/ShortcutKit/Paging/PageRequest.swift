import Foundation

/// A request for one page of a list, and the one place that decides what the request carries.
///
/// The API rejects (with a 422) a request that carries a cursor together with anything but `fields`. So a first page
/// carries the caller's parameters and `fields`, and a next page, made with ``next(cursor:)``, carries only the
/// `cursor` and `fields`. The next page's request has no way to hold the caller's parameters, so no operation can build
/// a cursor request with extra ones. The cursor already stands for the limit, order and filters of the first page.
///
/// A list that cannot be read without a parameter, such as the story or epic whose agent sessions are listed, names
/// that parameter as `carrying`. It is the one thing a next page carries besides the cursor, because the list is
/// meaningless without it.
package struct PageRequest<Item: Decodable & Sendable>: APIRequest {
    package typealias Response = Page<Item>

    package let method: HTTPMethod = .get
    package let path: String
    package let pathScope: APIRequestPathScope

    private let parameters: [URLQueryItem]
    private let fields: URLQueryItem?
    private let carried: [URLQueryItem]
    private let cursorName: String
    private let cursor: String?

    /// A request for the first page.
    ///
    /// - Parameters:
    ///   - path: The path of the list, such as `/epics`.
    ///   - parameters: The caller's parameters, such as `limit` and ordering.
    ///   - fields: The `fields` query item of the selection, or `nil` to leave it out and get every field.
    ///   - carrying: Parameters that every page of the list needs, which a next page sends again with its cursor.
    ///   - cursorName: The name of the query parameter that holds the cursor. It is `cursor` for nearly every list.
    package init(
        path: String,
        parameters: [URLQueryItem] = [],
        fields: URLQueryItem?,
        carrying carried: [URLQueryItem] = [],
        cursorName: String = "cursor",
        scope: APIRequestPathScope = .scoped
    ) {
        self.init(
            path: path, pathScope: scope, parameters: parameters, fields: fields, carried: carried,
            cursorName: cursorName, cursor: nil)
    }

    private init(
        path: String,
        pathScope: APIRequestPathScope,
        parameters: [URLQueryItem],
        fields: URLQueryItem?,
        carried: [URLQueryItem],
        cursorName: String,
        cursor: String?
    ) {
        self.path = path
        self.pathScope = pathScope
        self.parameters = parameters
        self.fields = fields
        self.carried = carried
        self.cursorName = cursorName
        self.cursor = cursor
    }

    /// A request for the page that follows one, carrying only `cursor`, `fields` and what the list carries.
    package func next(cursor: String) -> PageRequest {
        PageRequest(
            path: path, pathScope: pathScope, parameters: [], fields: fields, carried: carried,
            cursorName: cursorName, cursor: cursor)
    }

    package var queryItems: [URLQueryItem] {
        if let cursor {
            return carried + [URLQueryItem(name: cursorName, value: cursor)] + (fields.map { [$0] } ?? [])
        }

        return carried + parameters + (fields.map { [$0] } ?? [])
    }
}
