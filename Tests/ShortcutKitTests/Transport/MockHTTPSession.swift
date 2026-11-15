import Foundation
import ShortcutKit
import Transport

final class MockHTTPSession: HTTPSessioning, HTTPTransport, @unchecked Sendable {
    private let data: Data
    private let statusCode: Int
    private let headers: [String: String]

    init(data: Data, statusCode: Int, headers: [String: String] = [:]) {
        self.data = data
        self.statusCode = statusCode
        self.headers = headers
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        let response = HTTPURLResponse(
            url: request.url!, statusCode: statusCode, httpVersion: nil, headerFields: headers
        )!
        return (data, response)
    }
}
