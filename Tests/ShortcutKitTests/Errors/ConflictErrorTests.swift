import Foundation
import ShortcutKit
import Testing

@Suite struct ConflictErrorTests {
    private static let token = "11111111-2222-3333-4444-555555555555"

    @Test func a409IsAConflictAndCarriesTheMessage() async throws {
        let message = "Session has changed; reload before updating."

        let error = try await failure(body: #"{"message":"\#(message)"}"#)

        #expect(error == .conflict(Self.response(message: message)))
        #expect("\(error)" == "conflict (GET /api/v4/acme/resource, HTTP 409): \(message)")
    }

    @Test func a409WithoutAMessageIsStillAConflict() async throws {
        #expect(try await failure(body: "") == .conflict(Self.response(message: nil)))
    }

    @Test func aTokenInTheMessageOfAConflictIsRedacted() async throws {
        let error = try await failure(body: #"{"message":"rejected \#(Self.token) for acme"}"#)

        #expect(!"\(error)".contains(Self.token))
    }

    private static func response(message: String?) -> ShortcutError.Response {
        ShortcutError.Response(method: "GET", path: "/api/v4/acme/resource", status: 409, message: message)
    }

    private func failure(body: String) async throws -> ShortcutError {
        let client = ShortcutClient(
            identity: Identity(token: Self.token, workspace: "acme"),
            configuration: Configuration(transport: MockHTTPSession(data: Data(body.utf8), statusCode: 409))
        )

        do {
            _ = try await client.perform(GetResourceRequest())
        } catch let error as ShortcutError {
            return error
        }

        throw SuccessWhereAFailureWasExpected()
    }

    private struct SuccessWhereAFailureWasExpected: Error {}
}
