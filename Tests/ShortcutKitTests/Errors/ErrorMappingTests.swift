import Foundation
import ShortcutKit
import Testing

@Suite struct ErrorMappingTests {
    private static let token = "11111111-2222-3333-4444-555555555555"

    // MARK: - Status

    @Test func a401IsUnauthorizedAndNamesTheIdentityWithoutTheToken() async throws {
        let client = makeClient(statusCode: 401)

        let error = try await failure(of: client)

        #expect(
            error == .unauthorized(identity: client.identity.id, response: Self.response(status: 401, message: nil)))
        #expect(!"\(error)".contains(Self.token))
    }

    @Test func a403IsForbiddenAndNotUnauthorized() async throws {
        #expect(
            try await failure(of: makeClient(statusCode: 403)) == .forbidden(Self.response(status: 403, message: nil)))
    }

    @Test func a404IsNotFound() async throws {
        #expect(
            try await failure(of: makeClient(statusCode: 404)) == .notFound(Self.response(status: 404, message: nil)))
    }

    @Test(arguments: [400, 422])
    func a400Or422IsValidation(status: Int) async throws {
        let error = try await failure(of: makeClient(statusCode: status))

        #expect(error == .validation(fields: nil, response: Self.response(status: status, message: nil)))
    }

    @Test(arguments: [500, 502, 503, 599])
    func a5xxIsServer(status: Int) async throws {
        #expect(
            try await failure(of: makeClient(statusCode: status))
                == .server(Self.response(status: status, message: nil)))
    }

    @Test(arguments: [301, 402, 409, 418])
    func anyOtherStatusIsUnexpected(status: Int) async throws {
        #expect(
            try await failure(of: makeClient(statusCode: status))
                == .unexpected(Self.response(status: status, message: nil)))
    }

    @Test func theRequestIsNamedWithoutItsQueryOrTheToken() async throws {
        let client = makeClient(statusCode: 404)

        do {
            _ = try await client.perform(
                GetResourceRequest(queryItems: [URLQueryItem(name: "cursor", value: "secret-cursor")]))
            Issue.record("Expected a throw")
        } catch let error as ShortcutError {
            guard case .notFound(let response) = error else {
                Issue.record("Expected notFound")
                return
            }

            #expect(response.method == "GET")
            #expect(response.path == "/api/v4/acme/resource")
            #expect("\(error)" == "not found (GET /api/v4/acme/resource, HTTP 404)")
            #expect(!"\(error)".contains("secret-cursor"))
            #expect(!"\(error)".contains(Self.token))
        }
    }

    // MARK: - Server text

    @Test func theMessageComesFromTheBody() async throws {
        let client = makeClient(statusCode: 404, body: #"{"message":"Story not found"}"#)

        #expect(try await failure(of: client) == .notFound(Self.response(status: 404, message: "Story not found")))
    }

    @Test func aTokenAndBearerTextInTheMessageAreRedacted() async throws {
        let body = #"{"message":"Bad token \#(Self.token) sent as Bearer abc.def-123 for acme"}"#
        let client = makeClient(statusCode: 401, body: body)

        guard case .unauthorized(_, let response) = try await failure(of: client) else {
            Issue.record("Expected unauthorized")
            return
        }

        let message = try #require(response.message)
        #expect(!message.contains(Self.token))
        #expect(!message.contains("abc.def-123"))
        #expect(message.contains("[redacted]"))
        #expect(message.contains("for acme"))
    }

    // MARK: - Fields and restrictions

    /// Observed: live 400 from `GET /stories?limit=-1`, and `?order_by=bogus`, on 2026-12-09.
    @Test func aRejectedFieldIsNamedWithWhatWasExpectedOfIt() async throws {
        let body = #"{"message":"The request included invalid or missing parameters.","errors":{"limit":["not",["An integer between 1 and 100",-1]]}}"#

        guard case .validation(let fields, _) = try await failure(of: makeClient(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "limit", reason: "An integer between 1 and 100")])
    }

    @Test func aFieldThatMustBeOneOfSeveralValuesListsThem() async throws {
        let body = #"{"errors":{"order_by":["not",[["updated_at","position","created_at"],"bogus"]]}}"#

        guard case .validation(let fields, _) = try await failure(of: makeClient(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "order_by", reason: "must be one of updated_at, position, created_at")])
    }

    @Test func theValueThatWasSentIsNeverInAReason() async throws {
        let body = #"{"errors":{"name":["not",["A string",{"secret":"hunter2"}]]}}"#

        guard case .validation(let fields, _) = try await failure(of: makeClient(statusCode: 422, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "name", reason: "A string")])
    }

    @Test func aFieldWithAShapeThatIsNotRecognisedIsStillNamed() async throws {
        let body = #"{"errors":{"b":["missing-key"],"a":{"nested":1}}}"#

        guard case .validation(let fields, _) = try await failure(of: makeClient(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "a", reason: nil), .init(name: "b", reason: nil)])
    }

    @Test(arguments: [#"{"message":"No"}"#, #"{"errors":{}}"#, #"{"errors":"nope"}"#, "not json", ""])
    func aBodyWithNoFieldsLeavesThemUnknown(body: String) async throws {
        guard case .validation(let fields, _) = try await failure(of: makeClient(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == nil)
    }

    @Test func aTokenInAReasonIsRedacted() async throws {
        let body = #"{"errors":{"name":["not",["Bearer \#(Self.token)",1]]}}"#

        guard case .validation(let fields, _) = try await failure(of: makeClient(statusCode: 400, body: body)) else {
            Issue.record("Expected validation")
            return
        }

        #expect(fields == [.init(name: "name", reason: "[redacted]")])
    }

    /// Observed: live 403 from `GET /documents` in a workspace with docs switched off, on 2026-12-09.
    @Test func aDisabledFeatureIsForbiddenWithItsTag() async throws {
        let body = #"{"feature_tag":"docs","message":"The docs feature is not enabled for this workspace."}"#

        #expect(
            try await failure(of: makeClient(statusCode: 403, body: body))
                == .forbidden(
                    .init(
                        method: "GET", path: "/api/v4/acme/resource", status: 403,
                        message: "The docs feature is not enabled for this workspace.",
                        restriction: .featureDisabled(tag: "docs"))))
    }

    /// Observed: none. The body is the spec's `UnusableEntitlementError`, and no live call has returned one.
    @Test func anEntitlementViolationIsForbiddenWithItsTag() async throws {
        let body = #"{"reason_tag":"entitlement-violation","entitlement_tag":"max-teams","message":"Upgrade to add teams."}"#

        #expect(
            try await failure(of: makeClient(statusCode: 403, body: body))
                == .forbidden(
                    .init(
                        method: "GET", path: "/api/v4/acme/resource", status: 403,
                        message: "Upgrade to add teams.", restriction: .entitlement(tag: "max-teams"))))
    }

    @Test(arguments: [
        #"{"feature_tag":""}"#, #"{"feature_tag":7}"#, #"{"message":"No"}"#, "",
        #"{"entitlement_tag":"max-teams"}"#,
        #"{"reason_tag":"something-else","entitlement_tag":"max-teams"}"#,
        #"{"reason_tag":"entitlement-violation","entitlement_tag":""}"#,
        #"{"reason_tag":"entitlement-violation","entitlement_tag":"\#(String(repeating: "x", count: 64))"}"#,
    ])
    func aForbiddenBodyWithoutAUsableTagHasNoRestriction(body: String) async throws {
        guard case .forbidden(let response) = try await failure(of: makeClient(statusCode: 403, body: body)) else {
            Issue.record("Expected forbidden")
            return
        }

        #expect(response.restriction == nil)
    }

    @Test func aTagOnAnotherStatusIsNotARestriction() async throws {
        let body = #"{"feature_tag":"docs"}"#

        guard case .notFound(let response) = try await failure(of: makeClient(statusCode: 404, body: body)) else {
            Issue.record("Expected notFound")
            return
        }

        #expect(response.restriction == nil)
    }

    @Test func aMessageAtTheSpecLimitIsKeptWhole() async throws {
        let message = String(String(repeating: "word ", count: 52).prefix(256))
        let client = makeClient(statusCode: 403, body: #"{"message":"\#(message)"}"#)

        #expect(try await failure(of: client) == .forbidden(Self.response(status: 403, message: message)))
    }

    @Test func aLongerMessageIsCutAndMarked() async throws {
        let client = makeClient(statusCode: 500, body: #"{"message":"\#(String(repeating: "word ", count: 60))"}"#)

        guard case .server(let response) = try await failure(of: client) else {
            Issue.record("Expected server")
            return
        }

        #expect(response.message == String(String(repeating: "word ", count: 60).prefix(256)) + "…")
    }

    @Test(arguments: [
        "internal stack trace at line 42",
        #"{"error":"no message here"}"#,
        #"{"message":42}"#,
        #"{"message":"   "}"#,
        #"["message"]"#,
    ])
    func aBodyWithoutAUsableMessageGivesNoText(body: String) async throws {
        let client = makeClient(statusCode: 500, body: body)

        guard case .server(let response) = try await failure(of: client) else {
            Issue.record("Expected server")
            return
        }

        #expect(response.message == nil)
    }

    // MARK: - Local failures

    @Test func aNetworkFailureIsTransportWithASafeSummary() async throws {
        let client = makeClient(transport: ThrowingHTTPSession(error: URLError(.notConnectedToInternet)))

        #expect(try await failure(of: client) == .transport(summary: "there is no network connection"))
    }

    @Test func anyOtherFailureIsTransportWithoutTheUnderlyingErrorText() async throws {
        let client = makeClient(transport: ThrowingHTTPSession(error: SessionFailure()))

        let error = try await failure(of: client)

        #expect(error == .transport(summary: "the request failed"))
        #expect(!"\(error)".contains("SessionFailure"))
    }

    @Test func aResponseThatCannotBeDecodedIsDecodingWithoutThePayload() async throws {
        let client = makeClient(statusCode: 200, body: #"{"id":5,"name":"Top Secret Name"}"#)

        guard case .decoding(let location) = try await failure(of: client) else {
            Issue.record("Expected decoding")
            return
        }

        #expect(location.contains("id"))
        #expect(!location.contains("Top Secret Name"))
    }

    @Test(arguments: [URLError.Code.cannotFindHost, .cannotConnectToHost, .dnsLookupFailed])
    func aHostThatCannotBeReachedIsTransportWithASafeSummary(code: URLError.Code) async throws {
        let client = makeClient(transport: ThrowingHTTPSession(error: URLError(code)))

        #expect(try await failure(of: client) == .transport(summary: "the host could not be reached"))
    }

    @Test(arguments: [
        URLError.Code.secureConnectionFailed, .serverCertificateUntrusted, .serverCertificateHasBadDate,
        .serverCertificateHasUnknownRoot, .serverCertificateNotYetValid, .clientCertificateRejected,
    ])
    func aFailedSecureConnectionIsTransportWithASafeSummary(code: URLError.Code) async throws {
        let client = makeClient(transport: ThrowingHTTPSession(error: URLError(code)))

        #expect(try await failure(of: client) == .transport(summary: "a secure connection could not be made"))
    }

    @Test func aURLErrorWithNoSpecificSummaryIsTransportWithTheGenericOne() async throws {
        let client = makeClient(transport: ThrowingHTTPSession(error: URLError(.badServerResponse)))

        #expect(try await failure(of: client) == .transport(summary: "the request failed"))
    }

    @Test func anErrorThatIsAlreadyAShortcutErrorIsPassedOnUnchanged() async throws {
        let original = ShortcutError.validation(fields: [.init(name: "name", reason: "too long")], response: nil)
        let client = makeClient(transport: ThrowingHTTPSession(error: original))

        #expect(try await failure(of: client) == original)
    }

    @Test func aBaseURLThatCannotBuildARequestIsTransportAndNothingIsSent() async throws {
        let transport = CapturingHTTPSession()
        let client = ShortcutClient(
            identity: Identity(token: Self.token, workspace: "acme"),
            configuration: Configuration(baseURL: URL(string: "not-a-url")!, transport: transport)
        )

        #expect(try await failure(of: client) == .transport(summary: "the request URL was invalid"))
        #expect(transport.capturedRequest == nil)
    }

    @Test func aResponseThatIsNotHTTPIsTransport() async throws {
        struct NonHTTPTransport: HTTPTransport {
            func data(for request: URLRequest) async throws -> (Data, URLResponse) {
                (Data(), URLResponse())
            }
        }

        let client = makeClient(transport: NonHTTPTransport())

        #expect(try await failure(of: client) == .transport(summary: "the response was not an HTTP response"))
    }

    @Test func aNullWhereAValueIsRequiredIsDecodingAndSaysItWasMissing() async throws {
        let client = makeClient(statusCode: 200, body: #"{"id":null,"name":"Top Secret Name"}"#)

        guard case .decoding(let location) = try await failure(of: client) else {
            Issue.record("Expected decoding")
            return
        }

        #expect(location.contains("was missing"))
        #expect(!location.contains("Top Secret Name"))
    }

    // MARK: - Cancellation

    @Test func cancellationIsNotMapped() async throws {
        let client = makeClient(transport: ThrowingHTTPSession(error: CancellationError()))

        do {
            _ = try await client.perform(GetResourceRequest())
            Issue.record("Expected a throw")
        } catch {
            #expect(error is CancellationError)
        }
    }

    // MARK: - Helpers

    /// What a failure of ``GetResourceRequest`` answers with.
    private static func response(status: Int, message: String?) -> ShortcutError.Response {
        .init(method: "GET", path: "/api/v4/acme/resource", status: status, message: message)
    }

    private func makeClient(statusCode: Int, body: String = "") -> ShortcutClient {
        makeClient(transport: MockHTTPSession(data: Data(body.utf8), statusCode: statusCode))
    }

    private func makeClient(transport: some HTTPTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: Self.token, workspace: "acme"),
            configuration: Configuration(transport: transport)
        )
    }

    private func failure(of client: ShortcutClient) async throws -> ShortcutError {
        do {
            _ = try await client.perform(GetResourceRequest())
        } catch let error as ShortcutError {
            return error
        }

        throw SuccessWhereAFailureWasExpected()
    }

    private struct SuccessWhereAFailureWasExpected: Error {}
}
