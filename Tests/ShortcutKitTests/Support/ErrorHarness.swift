import Foundation
import ShortcutKit

/// A client whose transport answers with a fixed response, for tests of how a failure becomes a ``ShortcutError``.
enum ErrorHarness {
    static let token = "11111111-2222-3333-4444-555555555555"

    /// What a failure of ``GetResourceRequest`` answers with.
    static func response(status: Int, message: String?) -> ShortcutError.Response {
        .init(method: "GET", path: "/api/v4/acme/resource", status: status, message: message)
    }

    static func client(statusCode: Int, body: String = "") -> ShortcutClient {
        client(transport: MockHTTPSession(data: Data(body.utf8), statusCode: statusCode))
    }

    static func client(transport: some HTTPTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: token, workspace: "acme"),
            configuration: Configuration(transport: transport)
        )
    }

    static func failure(of client: ShortcutClient) async throws -> ShortcutError {
        do {
            _ = try await client.perform(GetResourceRequest())
        } catch let error as ShortcutError {
            return error
        }

        throw SuccessWhereAFailureWasExpected()
    }

    private struct SuccessWhereAFailureWasExpected: Error {}
}
