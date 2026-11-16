import Foundation
import HTTPTypes
import ShortcutKit
import Testing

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

    @Test func sendsTheGivenValueAsTheWholeAuthorizationHeader() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            authorization: "Bearer abc",
            session: session
        )

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer abc")
    }

    @Test func buildsCorrectURL() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/resource")
    }

    @Test func buildsCorrectURLWithScopedPathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(pathPrefix: "workspace", session: session)

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/workspace/resource")
    }

    @Test func baseURLScopedRequestsIgnorePathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(pathPrefix: "workspace", session: session)

        _ = try? await client.perform(GetRootResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/root-resource")
    }

    @Test func trimsSlashesFromThePathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(pathPrefix: "/workspace/", session: session)

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/workspace/resource")
    }

    @Test func leavesThePathUnchangedForAnEmptyPathPrefix() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(pathPrefix: "/", session: session)

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.example.com/api/v4/resource")
    }

    @Test func appendsQueryItems() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(session: session)
        _ = try? await client.perform(
            GetResourceRequest(queryItems: [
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

    @Test(arguments: [301, 400, 401, 403, 404, 422, 429, 500, 503])
    func throwsAFailureCarryingTheStatusForAnyNonSuccess(status: Int) async throws {
        let client = makeClient(session: MockHTTPSession(data: Data(), statusCode: status))

        let failure = await failure(from: client)

        #expect(failure?.status == status)
    }

    @Test func aFailureCarriesTheBodyAndTheHeaders() async throws {
        let body = Data(#"{"message":"nope"}"#.utf8)
        let client = makeClient(
            session: MockHTTPSession(data: body, statusCode: 429, headers: ["Retry-After": "30"])
        )

        let failure = try #require(await failure(from: client))

        #expect(failure.body == body)
        #expect(failure.headers[.init("Retry-After")!] == "30")
    }

    @Test func aResponseThatIsNotHTTPIsInvalid() async throws {
        struct NonHTTPSession: HTTPTransport {
            func data(for request: URLRequest) async throws -> (Data, URLResponse) {
                (Data(), URLResponse())
            }
        }

        let client = makeClient(session: NonHTTPSession())

        await #expect(throws: HTTPClientError.invalidResponse) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    @Test func aBaseURLWithoutASchemeOrHostIsInvalidAndNothingIsSent() async throws {
        let session = CapturingHTTPSession()
        let client = HTTPClient(baseURL: URL(string: "not-a-url")!, authorization: "test-token", session: session)

        await #expect(throws: HTTPClientError.invalidURL) {
            _ = try await client.perform(GetResourceRequest())
        }

        #expect(session.capturedRequest == nil)
    }

    // MARK: - Diagnostics

    @Test func theCredentialNeverAppearsInADescriptionOrADump() {
        let client = HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            authorization: "Bearer s3cr3t-token",
            pathPrefix: "workspace"
        )
        var dumped = ""
        dump(client, to: &dumped)

        for text in [client.description, String(describing: client), String(reflecting: client), dumped] {
            #expect(!text.contains("s3cr3t-token"), "\(text)")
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

    private func makeClient(pathPrefix: String? = nil, session: any HTTPTransport) -> HTTPClient {
        HTTPClient(
            baseURL: URL(string: "https://api.example.com/api/v4")!,
            authorization: "test-token",
            pathPrefix: pathPrefix,
            session: session
        )
    }

    private func failure(from client: HTTPClient) async -> HTTPFailure? {
        do {
            _ = try await client.perform(GetResourceRequest())
            return nil
        } catch {
            return error as? HTTPFailure
        }
    }

    private func fixture(named name: String) throws -> Data {
        try Fixture.data(named: name, in: .module)
    }
}
