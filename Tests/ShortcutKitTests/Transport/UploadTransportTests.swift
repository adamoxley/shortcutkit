import Foundation
import ShortcutKit
import Synchronization
import Testing

@Suite struct UploadTransportTests {
    /// Known behaviour: a transport that only implements `data(for:)` still works for an upload. It is given the
    /// body's bytes as the body, and is told once, when the response arrives, that every byte was sent.
    @Test func aTransportWithoutStreamingGetsTheBodyAndOneProgressReport() async throws {
        let transport = BodyCapturingTransport()
        let bytes = Data("twelve bytes".utf8)
        let body = UploadBody(length: Int64(bytes.count)) { InputStream(data: bytes) }
        let reports = Mutex<[Int64]>([])

        let (data, _) = try await transport.upload(
            for: URLRequest(url: URL(string: "https://example.test/files")!), body: body
        ) { sent in
            reports.withLock { $0.append(sent) }
        }

        #expect(transport.body == bytes)
        #expect(String(bytes: data, encoding: .utf8) == "done")
        #expect(reports.withLock { $0 } == [12])
    }
}

private final class BodyCapturingTransport: HTTPTransport, @unchecked Sendable {
    private let captured = Mutex<Data?>(nil)

    var body: Data? { captured.withLock { $0 } }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        captured.withLock { $0 = request.httpBody }

        return (
            Data("done".utf8),
            HTTPURLResponse(url: request.url!, statusCode: 201, httpVersion: nil, headerFields: nil)!
        )
    }
}
