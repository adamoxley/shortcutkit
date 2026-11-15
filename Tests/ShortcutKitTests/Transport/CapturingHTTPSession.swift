import Foundation
import ShortcutKit

final class CapturingHTTPSession: HTTPTransport, @unchecked Sendable {
    private(set) var capturedRequest: URLRequest?

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        capturedRequest = request
        throw RequestCaptured()
    }
}
