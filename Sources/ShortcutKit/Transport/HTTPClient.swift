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

    /// How long an upload may go without sending or receiving a byte. The API can take a while to answer once the last
    /// byte of a large file is sent, so this is longer than the 60 seconds a `URLSession` waits by default.
    private static let uploadTimeout: TimeInterval = 300

    /// Sends `body` as the body of `request`, which has none of its own, and decodes the response.
    ///
    /// - Parameters:
    ///   - contentType: The `Content-Type` of the body, such as `multipart/form-data; boundary=…`.
    ///   - progress: Told how many bytes have been sent so far.
    package func upload<R: APIRequest>(
        _ request: R,
        contentType: String,
        body: UploadBody,
        progress: @escaping @Sendable (Int64) -> Void
    ) async throws -> R.Response where R.Response: Decodable {
        var urlRequest = try buildURLRequest(from: request)

        urlRequest.setValue(contentType, forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = Self.uploadTimeout

        let (data, response) = try await session.upload(for: urlRequest, body: body, progress: progress)

        try validate(response, body: data, for: urlRequest)

        return try decoder.decode(R.Response.self, from: data)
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

        let method = request.method

        if method.body != nil {
            fields[.contentType] = "application/json"
        }

        var httpRequest = HTTPRequest(
            method: method.requestMethod,
            scheme: scheme,
            authority: authority,
            path: fullPath
        )

        httpRequest.headerFields = fields

        guard var urlRequest = URLRequest(httpRequest: httpRequest) else {
            throw HTTPClientError.invalidURL
        }

        urlRequest.httpBody = try method.body?.encode()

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
