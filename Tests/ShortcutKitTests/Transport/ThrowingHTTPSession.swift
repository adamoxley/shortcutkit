import Foundation
import ShortcutKit

struct SessionFailure: Error {}

/// A transport that always fails with `error`.
struct ThrowingHTTPSession: HTTPTransport {
    var error: any Error = SessionFailure()

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        throw error
    }
}
