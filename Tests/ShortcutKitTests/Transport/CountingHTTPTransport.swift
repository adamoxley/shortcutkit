import Foundation
import ShortcutKit

/// Answers every request with one status, and counts how many it was asked.
final class CountingHTTPTransport: HTTPTransport, @unchecked Sendable {
    private let statusCode: Int
    private let headers: [String: String]
    private let lock = NSLock()
    private var count = 0

    init(statusCode: Int, headers: [String: String] = [:]) {
        self.statusCode = statusCode
        self.headers = headers
    }

    var requestCount: Int {
        lock.withLock { count }
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        lock.withLock { count += 1 }

        let response = HTTPURLResponse(
            url: request.url!, statusCode: statusCode, httpVersion: nil, headerFields: headers
        )!
        return (Data(), response)
    }
}
