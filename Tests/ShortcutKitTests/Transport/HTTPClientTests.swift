import Foundation
import HTTPTypes
import Testing
import Transport

@Suite struct HTTPClientTests {

    // MARK: - Request structure

    @Test func buildsURLRequestWithAuthAndAcceptHeaders() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "test-token")
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
    }

    @Test func buildsCorrectURL() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/resource")
    }

    @Test func buildsCorrectURLFromDynamicBaseURLProvider() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(
            baseURLProvider: { URL(string: "https://api.example.com/api/v4/workspace")! },
            tokenProvider: { "test-token" },
            session: session
        )

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/workspace/resource")
    }

    @Test func buildsCorrectURLWithScopedPathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "test-token" },
            pathPrefixProvider: { "workspace" },
            session: session
        )

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/workspace/resource")
    }

    @Test func baseURLScopedRequestsIgnorePathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "test-token" },
            pathPrefixProvider: { "workspace" },
            session: session
        )

        _ = try? await client.perform(GetRootResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/root-resource")
    }

    @Test func appendsQueryItems() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        _ = try? await client.perform(GetResourceRequest(queryItems: [
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "per_page", value: "25"),
        ]))

        let request = try #require(session.capturedRequest)
        let url = try #require(request.url?.absoluteString)
        #expect(url.contains("page=1"))
        #expect(url.contains("per_page=25"))
    }

    @Test func setsContentTypeAndBodyForPostRequests() async throws {
        let expectedData = Data(#"{"name":"test"}"#.utf8)
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        try? await client.perform(PostResourceRequest(body: .data(expectedData)))

        let request = try #require(session.capturedRequest)
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(request.httpBody == expectedData)
    }

    @Test func doesNotSetContentTypeOrBodyForGetRequests() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.value(forHTTPHeaderField: "Content-Type") == nil)
        #expect(request.httpBody == nil)
    }

    @Test func mergesPerRequestHeaderFields() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        _ = try? await client.perform(GetResourceRequest(extraHeaders: [.init("X-Custom")!: "value"]))

        let request = try #require(session.capturedRequest)
        #expect(request.value(forHTTPHeaderField: "X-Custom") == "value")
    }

    // MARK: - Response handling

    @Test func decodesSuccessfulResponseFromFixture() async throws {
        let data = try fixture(named: "resource")
        let client = makeClient(session: MockHTTPSession(data: data, statusCode: 200))

        let response = try await client.perform(GetResourceRequest())

        #expect(response.id == "abc-123")
        #expect(response.name == "Test Resource")
    }

    @Test func succeedsOnVoidResponseFor204() async throws {
        let client = makeClient(session: MockHTTPSession(data: Data(), statusCode: 204))

        try await client.perform(DeleteResourceRequest())
    }

    @Test func throwsUnauthorizedFor401() async throws {
        let client = makeClient(session: MockHTTPSession(data: Data(), statusCode: 401))

        await #expect(throws: HTTPClientError.unauthorized) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    @Test func throwsUnexpectedStatusCodeForServerErrors() async throws {
        let client = makeClient(session: MockHTTPSession(data: Data(), statusCode: 500))

        await #expect(throws: HTTPClientError.unexpectedStatusCode(500)) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    @Test func sendsTheTokenProvidersValueAsTheWholeAuthorizationHeader() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "Bearer abc" },
            session: session
        )

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer abc")
    }

    @Test func trimsSlashesFromThePathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "test-token" },
            pathPrefixProvider: { "/workspace/" },
            session: session
        )

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/workspace/resource")
    }

    @Test func leavesThePathUnchangedForAnEmptyPathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "test-token" },
            pathPrefixProvider: { "/" },
            session: session
        )

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/resource")
    }

    // MARK: - Unauthorized hook

    @Test func runsTheUnauthorizedHandlerOnceFor401() async throws {
        let counter = CallCounter()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "test-token" },
            session: MockHTTPSession(data: Data(), statusCode: 401),
            unauthorizedHandler: { await counter.increment() }
        )

        await #expect(throws: HTTPClientError.unauthorized) {
            _ = try await client.perform(GetResourceRequest())
        }

        #expect(await counter.count == 1)
    }

    @Test func doesNotRunTheUnauthorizedHandlerFor500() async throws {
        let counter = CallCounter()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "test-token" },
            session: MockHTTPSession(data: Data(), statusCode: 500),
            unauthorizedHandler: { await counter.increment() }
        )

        _ = try? await client.perform(GetResourceRequest())

        #expect(await counter.count == 0)
    }

    // MARK: - Token

    @Test func throwsMissingTokenWhenProviderReturnsEmpty() async throws {
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "" },
            session: CapturingHTTPSession()
        )

        await #expect(throws: HTTPClientError.missingToken) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    @Test func propagatesTokenProviderError() async throws {
        struct TokenError: Error {}
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { throw TokenError() },
            session: CapturingHTTPSession()
        )

        await #expect(throws: TokenError.self) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    // MARK: - Cancellation

    @Test func cancellationPropagates() async throws {
        let client = makeClient(session: BlockingHTTPSession())

        let task = Task { _ = try await client.perform(GetResourceRequest()) }
        task.cancel()

        await #expect(throws: CancellationError.self) {
            try await task.value
        }
    }

    private func makeClient(session: HTTPSessioning) -> HTTPClient {
        HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            tokenProvider: { "test-token" },
            session: session
        )
    }

    private func fixture(named name: String) throws -> Data {
        let url = try #require(Bundle.module.url(forResource: name, withExtension: "json"))
        return try Data(contentsOf: url)
    }
}
