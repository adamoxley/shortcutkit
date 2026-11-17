import Foundation

/// A request for one page of a list, and the one place that decides what the request carries.
///
/// The API rejects (with a 422) a request that carries a cursor together with anything but `fields`. So a first page
/// carries the caller's parameters and `fields`, and a next page, made with ``next(cursor:)``, carries only the
/// `cursor` and `fields`. The next page's request has no way to hold the caller's parameters, so no operation can build
/// a cursor request with extra ones. The cursor already stands for the limit, order and filters of the first page.
package struct PageRequest<Item: Decodable & Sendable>: APIRequest {
    package typealias Response = Page<Item>

    package let method: HTTPMethod = .get
    package let path: String
    package let pathScope: APIRequestPathScope

    private let parameters: [URLQueryItem]
    private let fields: URLQueryItem?
    private let cursor: String?
    private let reportsRequestedFields: Bool

    /// A request for the first page.
    ///
    /// - Parameters:
    ///   - path: The path of the list, such as `/epics`.
    ///   - parameters: The caller's parameters, such as `limit` and ordering.
    ///   - fields: The `fields` query item of the selection, or `nil` to leave it out and get every field.
    ///   - reportsRequestedFields: Whether the observer is told of a requested field the response leaves out. Only a
    ///     model that knows which of its fields can be null may ask for it.
    package init(
        path: String,
        parameters: [URLQueryItem] = [],
        fields: URLQueryItem?,
        scope: APIRequestPathScope = .scoped,
        reportsRequestedFields: Bool = false
    ) {
        self.init(
            path: path, pathScope: scope, parameters: parameters, fields: fields, cursor: nil,
            reportsRequestedFields: reportsRequestedFields)
    }

    private init(
        path: String,
        pathScope: APIRequestPathScope,
        parameters: [URLQueryItem],
        fields: URLQueryItem?,
        cursor: String?,
        reportsRequestedFields: Bool
    ) {
        self.path = path
        self.pathScope = pathScope
        self.parameters = parameters
        self.fields = fields
        self.cursor = cursor
        self.reportsRequestedFields = reportsRequestedFields
    }

    /// A request for the page that follows one, carrying only `cursor` and `fields`.
    package func next(cursor: String) -> PageRequest {
        PageRequest(
            path: path, pathScope: pathScope, parameters: [], fields: fields, cursor: cursor,
            reportsRequestedFields: reportsRequestedFields)
    }

    package var requestedFields: RequestedFields? {
        reportsRequestedFields ? .page(fields) : nil
    }

    package var queryItems: [URLQueryItem] {
        if let cursor {
            return [URLQueryItem(name: "cursor", value: cursor)] + (fields.map { [$0] } ?? [])
        }

        return parameters + (fields.map { [$0] } ?? [])
    }
}
