import Foundation
import ShortcutKit

struct SessionFailure: Error {}

struct ThrowingHTTPSession: HTTPTransport {
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        throw SessionFailure()
    }
}
