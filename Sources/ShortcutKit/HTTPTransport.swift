import Foundation

/// How requests reach the network.
///
/// The default is a `URLSession`. A test can supply its own, such as the mock transport in `ShortcutKitTesting`, so
/// code built on the SDK runs without a network.
public protocol HTTPTransport: Sendable {
    /// Sends `request` and returns the body and response.
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPTransport {}
