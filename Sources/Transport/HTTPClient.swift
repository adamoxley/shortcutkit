import Foundation
import HTTPTypes
import HTTPTypesFoundation

package struct HTTPClient: Sendable {

    package typealias TokenProvider = @Sendable () async throws -> String
    package typealias BaseURLProvider = @Sendable () async throws -> URL
    package typealias PathPrefixProvider = @Sendable () async throws -> String
    /// Called when the API answers 401, before the error is thrown, so the app can react in one place.
    package typealias UnauthorizedHandler = @Sendable () async -> Void

    private let baseURLProvider: BaseURLProvider
    private let pathPrefixProvider: PathPrefixProvider?
    private let tokenProvider: TokenProvider
    private let session: HTTPSessioning
    private let decoder: JSONDecoder
    private let unauthorizedHandler: UnauthorizedHandler?

    package init(
        baseURL: URL,
        tokenProvider: @escaping TokenProvider,
        pathPrefixProvider: PathPrefixProvider? = nil,
        session: HTTPSessioning = URLSession.shared,
        decoder: JSONDecoder = JSONDecoder(),
        unauthorizedHandler: UnauthorizedHandler? = nil
    ) {
        self.baseURLProvider = { baseURL }
        self.pathPrefixProvider = pathPrefixProvider
        self.tokenProvider = tokenProvider
        self.session = session
        self.decoder = decoder
        self.unauthorizedHandler = unauthorizedHandler
    }

    package init(
        baseURLProvider: @escaping BaseURLProvider,
        tokenProvider: @escaping TokenProvider,
        pathPrefixProvider: PathPrefixProvider? = nil,
        session: HTTPSessioning = URLSession.shared,
        decoder: JSONDecoder = JSONDecoder(),
        unauthorizedHandler: UnauthorizedHandler? = nil
    ) {
        self.baseURLProvider = baseURLProvider
        self.pathPrefixProvider = pathPrefixProvider
        self.tokenProvider = tokenProvider
        self.session = session
        self.decoder = decoder
        self.unauthorizedHandler = unauthorizedHandler
    }

    @discardableResult
    package func perform<R: APIRequest>(
        _ request: R
    ) async throws -> R.Response where R.Response: Decodable {
        let urlRequest = try await buildURLRequest(from: request)
        let (data, response) = try await session.data(for: urlRequest)

        try await validated(response)

        return try decoder.decode(R.Response.self, from: data)
    }

    package func perform<R: APIRequest>(
        _ request: R
    ) async throws where R.Response == Void {
        let urlRequest = try await buildURLRequest(from: request)
        let (_, response) = try await session.data(for: urlRequest)

        try await validated(response)
    }

    private func buildURLRequest<R: APIRequest>(from request: R) async throws -> URLRequest {
        let baseURL = try await baseURLProvider()

        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw HTTPClientError.invalidURL
        }

        let requestPath = request.path.hasPrefix("/") ? String(request.path.dropFirst()) : request.path
        let scopedPath = try await scopedPath(for: request, requestPath: requestPath)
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

        let token = try await tokenProvider()

        guard !token.isEmpty else {
            throw HTTPClientError.missingToken
        }

        var fields = request.headerFields

        fields[.authorization] = token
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

    private func scopedPath<R: APIRequest>(for request: R, requestPath: String) async throws -> String {
        guard request.pathScope == .scoped, let pathPrefixProvider else {
            return requestPath
        }

        let pathPrefix = try await pathPrefixProvider()
        let normalizedPrefix = pathPrefix.trimmingCharacters(in: CharacterSet(charactersIn: "/"))

        guard !normalizedPrefix.isEmpty else {
            return requestPath
        }

        return "\(normalizedPrefix)/\(requestPath)"
    }

    private func validated(_ response: URLResponse) async throws {
        do {
            try validate(response)
        } catch HTTPClientError.unauthorized {
            await unauthorizedHandler?()
            throw HTTPClientError.unauthorized
        }
    }

    private func validate(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HTTPClientError.invalidResponse
        }

        let status = HTTPResponse.Status(code: httpResponse.statusCode)

        switch status {
        case .ok, .created, .accepted, .nonAuthoritativeInformation, .noContent, .resetContent, .partialContent:
            break
        case .unauthorized:
            throw HTTPClientError.unauthorized
        default:
            throw HTTPClientError.unexpectedStatusCode(httpResponse.statusCode)
        }
    }
}
