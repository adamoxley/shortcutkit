import Foundation
import HTTPTypes
import HTTPTypesFoundation

/// Builds a URL request from an ``APIRequest``, sends it through a transport, and decodes the response. A response that
/// is not a success throws ``HTTPFailure`` with its status, body and headers. The client knows nothing about
/// Shortcut's errors: ``ShortcutClient`` turns a failure into a ``ShortcutError``.
package struct HTTPClient: Sendable, CustomStringConvertible, CustomReflectable {
    private let baseURL: URL
    private let authorization: String
    private let pathPrefix: String?
    private let session: any HTTPTransport
    private let decoder: JSONDecoder

    /// - Parameters:
    ///   - authorization: The whole `Authorization` header value, for example `Bearer abc`.
    ///   - pathPrefix: Added before the path of a request that is scoped, such as a workspace slug.
    package init(
        baseURL: URL,
        authorization: String,
        pathPrefix: String? = nil,
        session: any HTTPTransport = URLSession.shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURL = baseURL
        self.authorization = authorization
        self.pathPrefix = pathPrefix
        self.session = session
        self.decoder = decoder
    }

    package var description: String {
        "HTTPClient(baseURL: \(baseURL), authorization: \(Redaction.replacement))"
    }

    package var customMirror: Mirror {
        Mirror(
            self,
            children: [
                "baseURL": baseURL,
                "authorization": Redaction.replacement,
                "pathPrefix": pathPrefix as Any,
            ],
            displayStyle: .struct
        )
    }

    @discardableResult
    package func perform<R: APIRequest>(
        _ request: R
    ) async throws -> R.Response where R.Response: Decodable {
        let urlRequest = try buildURLRequest(from: request)
        let (data, response) = try await session.data(for: urlRequest)

        try validate(response, body: data, for: urlRequest)

        return try decoder.decode(R.Response.self, from: data)
    }

    package func perform<R: APIRequest>(
        _ request: R
    ) async throws where R.Response == Void {
        let urlRequest = try buildURLRequest(from: request)
        let (data, response) = try await session.data(for: urlRequest)

        try validate(response, body: data, for: urlRequest)
    }

    private func buildURLRequest<R: APIRequest>(from request: R) throws -> URLRequest {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw HTTPClientError.invalidURL
        }

        let requestPath = request.path.hasPrefix("/") ? String(request.path.dropFirst()) : request.path
        let scopedPath = scopedPath(for: request, requestPath: requestPath)
        components.path = (components.path as NSString).appendingPathComponent(scopedPath)

        if !request.queryItems.isEmpty {
            components.queryItems = request.queryItems
        }

        guard let scheme = components.scheme, let authority = components.host else {
            throw HTTPClientError.invalidURL
        }

        let fullPath: String = {
            guard let query = components.percentEncodedQuery else {
                return components.percentEncodedPath
            }

            return "\(components.percentEncodedPath)?\(query)"
        }()

        var fields = request.headerFields

        fields[.authorization] = authorization
        fields[.accept] = "application/json"

        if request.method.body != nil {
            fields[.contentType] = "application/json"
        }

        var httpRequest = HTTPRequest(
            method: request.method.requestMethod,
            scheme: scheme,
            authority: authority,
            path: fullPath
        )

        httpRequest.headerFields = fields

        guard var urlRequest = URLRequest(httpRequest: httpRequest) else {
            throw HTTPClientError.invalidURL
        }

        urlRequest.httpBody = try request.method.body?.encode()

        return urlRequest
    }

    private func scopedPath<R: APIRequest>(for request: R, requestPath: String) -> String {
        guard request.pathScope == .scoped, let pathPrefix else {
            return requestPath
        }

        let normalizedPrefix = pathPrefix.trimmingCharacters(in: CharacterSet(charactersIn: "/"))

        guard !normalizedPrefix.isEmpty else {
            return requestPath
        }

        return "\(normalizedPrefix)/\(requestPath)"
    }

    private func validate(_ response: URLResponse, body: Data, for request: URLRequest) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HTTPClientError.invalidResponse
        }

        let status = HTTPResponse.Status(code: httpResponse.statusCode)

        switch status {
        case .ok, .created, .accepted, .nonAuthoritativeInformation, .noContent, .resetContent, .partialContent:
            break
        default:
            throw HTTPFailure(
                method: request.httpMethod ?? "",
                path: request.url?.path ?? "",
                status: httpResponse.statusCode,
                body: body,
                headers: httpResponse.httpResponse?.headerFields ?? [:]
            )
        }
    }
}
