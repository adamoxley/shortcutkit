import Foundation
import ShortcutKit

final class BlockingHTTPSession: HTTPTransport, @unchecked Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await Task.sleep(for: .seconds(60))
        throw CancellationError()
    }
}
