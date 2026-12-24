import Foundation
import ShortcutKit
import Testing

/// How an HTTP status becomes a ``ShortcutError``, and where its message comes from.
@Suite struct ErrorMappingTests {
    @Test func a401IsUnauthorizedAndNamesTheIdentityWithoutTheToken() async throws {
        let client = ErrorHarness.client(statusCode: 401)

        let error = try await ErrorHarness.failure(of: client)

        #expect(
            error == .unauthorized(identity: client.identity.id, response: ErrorHarness.response(status: 401, message: nil)))
        #expect(!"\(error)".contains(ErrorHarness.token))
    }

    @Test func a403IsForbiddenAndNotUnauthorized() async throws {
        #expect(
            try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 403)) == .forbidden(ErrorHarness.response(status: 403, message: nil)))
    }

    @Test func a404IsNotFound() async throws {
        #expect(
            try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 404)) == .notFound(ErrorHarness.response(status: 404, message: nil)))
    }

    @Test(arguments: [400, 422])
    func a400Or422IsValidation(status: Int) async throws {
        let error = try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: status))

        #expect(error == .validation(fields: nil, response: ErrorHarness.response(status: status, message: nil)))
    }

    @Test(arguments: [500, 502, 503, 599])
    func a5xxIsServer(status: Int) async throws {
        #expect(
            try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: status))
                == .server(ErrorHarness.response(status: status, message: nil)))
    }

    @Test(arguments: [301, 402, 418])
    func anyOtherStatusIsUnexpected(status: Int) async throws {
        #expect(
            try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: status))
                == .unexpected(ErrorHarness.response(status: status, message: nil)))
    }

    @Test func theRequestIsNamedWithoutItsQueryOrTheToken() async throws {
        let client = ErrorHarness.client(statusCode: 404)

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
            #expect(!"\(error)".contains(ErrorHarness.token))
        }
    }

    // MARK: - Server text

    @Test func theMessageComesFromTheBody() async throws {
        let client = ErrorHarness.client(statusCode: 404, body: #"{"message":"Story not found"}"#)

        #expect(try await ErrorHarness.failure(of: client) == .notFound(ErrorHarness.response(status: 404, message: "Story not found")))
    }

    @Test func aTokenAndBearerTextInTheMessageAreRedacted() async throws {
        let body = #"{"message":"Bad token \#(ErrorHarness.token) sent as Bearer abc.def-123 for acme"}"#
        let client = ErrorHarness.client(statusCode: 401, body: body)

        guard case .unauthorized(_, let response) = try await ErrorHarness.failure(of: client) else {
            Issue.record("Expected unauthorized")
            return
        }

        let message = try #require(response.message)
        #expect(!message.contains(ErrorHarness.token))
        #expect(!message.contains("abc.def-123"))
        #expect(message.contains("[redacted]"))
        #expect(message.contains("for acme"))
    }
}
