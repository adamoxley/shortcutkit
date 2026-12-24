import Foundation
import ShortcutKit
import Testing

/// How a failure that never reaches an HTTP status, and a cancelled call, become errors.
@Suite struct TransportErrorTests {
    @Test func aNetworkFailureIsTransportWithASafeSummary() async throws {
        let client = ErrorHarness.client(transport: ThrowingHTTPSession(error: URLError(.notConnectedToInternet)))

        #expect(try await ErrorHarness.failure(of: client) == .transport(summary: "there is no network connection"))
    }

    @Test func anyOtherFailureIsTransportWithoutTheUnderlyingErrorText() async throws {
        let client = ErrorHarness.client(transport: ThrowingHTTPSession(error: SessionFailure()))

        let error = try await ErrorHarness.failure(of: client)

        #expect(error == .transport(summary: "the request failed"))
        #expect(!"\(error)".contains("SessionFailure"))
    }

    @Test func aResponseThatCannotBeDecodedIsDecodingWithoutThePayload() async throws {
        let client = ErrorHarness.client(statusCode: 200, body: #"{"id":5,"name":"Top Secret Name"}"#)

        guard case .decoding(let location) = try await ErrorHarness.failure(of: client) else {
            Issue.record("Expected decoding")
            return
        }

        #expect(location.contains("id"))
        #expect(!location.contains("Top Secret Name"))
    }

    @Test(arguments: [URLError.Code.cannotFindHost, .cannotConnectToHost, .dnsLookupFailed])
    func aHostThatCannotBeReachedIsTransportWithASafeSummary(code: URLError.Code) async throws {
        let client = ErrorHarness.client(transport: ThrowingHTTPSession(error: URLError(code)))

        #expect(try await ErrorHarness.failure(of: client) == .transport(summary: "the host could not be reached"))
    }

    @Test(arguments: [
        URLError.Code.secureConnectionFailed, .serverCertificateUntrusted, .serverCertificateHasBadDate,
        .serverCertificateHasUnknownRoot, .serverCertificateNotYetValid, .clientCertificateRejected,
    ])
    func aFailedSecureConnectionIsTransportWithASafeSummary(code: URLError.Code) async throws {
        let client = ErrorHarness.client(transport: ThrowingHTTPSession(error: URLError(code)))

        #expect(try await ErrorHarness.failure(of: client) == .transport(summary: "a secure connection could not be made"))
    }

    @Test func aURLErrorWithNoSpecificSummaryIsTransportWithTheGenericOne() async throws {
        let client = ErrorHarness.client(transport: ThrowingHTTPSession(error: URLError(.badServerResponse)))

        #expect(try await ErrorHarness.failure(of: client) == .transport(summary: "the request failed"))
    }

    @Test func anErrorThatIsAlreadyAShortcutErrorIsPassedOnUnchanged() async throws {
        let original = ShortcutError.validation(fields: [.init(name: "name", reason: "too long")], response: nil)
        let client = ErrorHarness.client(transport: ThrowingHTTPSession(error: original))

        #expect(try await ErrorHarness.failure(of: client) == original)
    }

    @Test func aBaseURLThatCannotBuildARequestIsTransportAndNothingIsSent() async throws {
        let transport = CapturingHTTPSession()
        let client = ShortcutClient(
            identity: Identity(token: ErrorHarness.token, workspace: "acme"),
            configuration: Configuration(baseURL: URL(string: "not-a-url")!, transport: transport)
        )

        #expect(try await ErrorHarness.failure(of: client) == .transport(summary: "the request URL was invalid"))
        #expect(transport.capturedRequest == nil)
    }

    @Test func aResponseThatIsNotHTTPIsTransport() async throws {
        struct NonHTTPTransport: HTTPTransport {
            func data(for request: URLRequest) async throws -> (Data, URLResponse) {
                (Data(), URLResponse())
            }
        }

        let client = ErrorHarness.client(transport: NonHTTPTransport())

        #expect(try await ErrorHarness.failure(of: client) == .transport(summary: "the response was not an HTTP response"))
    }

    @Test func aNullWhereAValueIsRequiredIsDecodingAndSaysItWasMissing() async throws {
        let client = ErrorHarness.client(statusCode: 200, body: #"{"id":null,"name":"Top Secret Name"}"#)

        guard case .decoding(let location) = try await ErrorHarness.failure(of: client) else {
            Issue.record("Expected decoding")
            return
        }

        #expect(location.contains("was missing"))
        #expect(!location.contains("Top Secret Name"))
    }

    // MARK: - Cancellation

    @Test func cancellationIsNotMapped() async throws {
        let client = ErrorHarness.client(transport: ThrowingHTTPSession(error: CancellationError()))

        do {
            _ = try await client.perform(GetResourceRequest())
            Issue.record("Expected a throw")
        } catch {
            #expect(error is CancellationError)
        }
    }
}
