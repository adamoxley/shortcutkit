import Foundation
import ShortcutKit
import Transport

final class CapturingHTTPSession: HTTPSessioning, HTTPTransport, @unchecked Sendable {
    private(set) var capturedRequest: URLRequest?

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        capturedRequest = request
        throw RequestCaptured()
    }
}
