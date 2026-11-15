import Foundation

/// How requests reach the network.
///
/// The default is a `URLSession`. Supply another conformance to change how requests are sent, for example to add
/// certificate pinning or a proxy, or to answer from canned data.
public protocol HTTPTransport: Sendable {
    /// Sends `request` and returns the body and response.
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPTransport {}
