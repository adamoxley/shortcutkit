import Foundation

/// How requests reach the network.
///
/// The default is a `URLSession`. Supply another conformance to change how requests are sent, for example to add
/// certificate pinning or a proxy, or to answer from canned data.
public protocol HTTPTransport: Sendable {
    /// Sends `request` and returns the body and response.
    func data(for request: URLRequest) async throws -> (Data, URLResponse)

    /// Sends `request` with `body` as its body, and returns the body and response.
    ///
    /// A transport that streams the body keeps it out of memory, and calls `progress` with the number of bytes sent so
    /// far as they go. The default reads the whole body, sends it with ``data(for:)`` and reports it all as sent when
    /// the response arrives, so a transport that only answers from canned data needs nothing more.
    ///
    /// - Parameters:
    ///   - request: The request, with no body of its own.
    ///   - body: The bytes to send.
    ///   - progress: Told how many bytes of the body have been sent. It may be called often, from any thread.
    func upload(
        for request: URLRequest,
        body: UploadBody,
        progress: @escaping @Sendable (Int64) -> Void
    ) async throws -> (Data, URLResponse)
}

/// The body of an upload: bytes that are read as they are sent, so a large body is never held in memory.
public struct UploadBody: Sendable {
    /// How many bytes the body holds.
    public let length: Int64

    /// Makes a stream of the body, from its first byte. A transport asks again when a request has to be sent again,
    /// such as after a redirect, and each stream is read once.
    public let makeStream: @Sendable () -> InputStream

    public init(length: Int64, makeStream: @escaping @Sendable () -> InputStream) {
        self.length = length
        self.makeStream = makeStream
    }
}

extension HTTPTransport {
    public func upload(
        for request: URLRequest,
        body: UploadBody,
        progress: @escaping @Sendable (Int64) -> Void
    ) async throws -> (Data, URLResponse) {
        var request = request
        let stream = body.makeStream()
        var bytes = Data()
        var buffer = [UInt8](repeating: 0, count: 65_536)

        stream.open()
        defer { stream.close() }

        while true {
            let count = stream.read(&buffer, maxLength: buffer.count)

            guard count > 0 else {
                if count < 0 { throw stream.streamError ?? URLError(.cannotOpenFile) }

                break
            }

            bytes.append(contentsOf: buffer[0..<count])
        }

        request.httpBody = bytes

        let result = try await data(for: request)

        progress(body.length)

        return result
    }
}

extension URLSession: HTTPTransport {
    /// Streams the body as `URLSession` sends it, and reports the bytes sent.
    public func upload(
        for request: URLRequest,
        body: UploadBody,
        progress: @escaping @Sendable (Int64) -> Void
    ) async throws -> (Data, URLResponse) {
        var request = request

        request.httpBodyStream = body.makeStream()
        request.setValue(String(body.length), forHTTPHeaderField: "Content-Length")

        return try await data(for: request, delegate: StreamedBodyDelegate(body: body, progress: progress))
    }
}

/// Reports the bytes a task has sent, and hands it a new stream when it needs to send the body again.
private final class StreamedBodyDelegate: NSObject, URLSessionTaskDelegate, Sendable {
    private let body: UploadBody
    private let progress: @Sendable (Int64) -> Void

    init(body: UploadBody, progress: @escaping @Sendable (Int64) -> Void) {
        self.body = body
        self.progress = progress
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didSendBodyData bytesSent: Int64,
        totalBytesSent: Int64,
        totalBytesExpectedToSend: Int64
    ) {
        progress(totalBytesSent)
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        needNewBodyStream completionHandler: @escaping @Sendable (InputStream?) -> Void
    ) {
        completionHandler(body.makeStream())
    }
}
