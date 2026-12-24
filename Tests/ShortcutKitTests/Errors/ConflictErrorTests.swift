import ShortcutKit
import Testing

@Suite struct ConflictErrorTests {
    @Test func a409IsAConflictAndCarriesTheMessage() async throws {
        let message = "Session has changed; reload before updating."

        let error = try await failure(body: #"{"message":"\#(message)"}"#)

        #expect(error == .conflict(ErrorHarness.response(status: 409, message: message)))
        #expect("\(error)" == "conflict (GET /api/v4/acme/resource, HTTP 409): \(message)")
    }

    @Test func a409WithoutAMessageIsStillAConflict() async throws {
        #expect(try await failure(body: "") == .conflict(ErrorHarness.response(status: 409, message: nil)))
    }

    @Test func aTokenInTheMessageOfAConflictIsRedacted() async throws {
        let error = try await failure(body: #"{"message":"rejected \#(ErrorHarness.token) for acme"}"#)

        #expect(!"\(error)".contains(ErrorHarness.token))
    }

    private func failure(body: String) async throws -> ShortcutError {
        try await ErrorHarness.failure(of: ErrorHarness.client(statusCode: 409, body: body))
    }
}
