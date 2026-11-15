import Foundation
import ShortcutKit
import Transport

final class BlockingHTTPSession: HTTPSessioning, HTTPTransport, @unchecked Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await Task.sleep(for: .seconds(60))
        throw CancellationError()
    }
}
