import Foundation

/// Receives an event for each request the client makes. The SDK never logs by itself, so what to do with an event
/// is up to the caller.
public struct Observer: Sendable {
    /// Something that happened to a request.
    public enum Event: Sendable {
        /// A request is about to be sent. `headers` has the value of every credential header replaced.
        case request(method: String, url: URL, headers: [String: String])

        /// A response arrived, whatever its status.
        case response(url: URL, status: Int)

        /// The request failed before a response arrived, or was cancelled.
        case failure(url: URL)
    }

    private let handler: @Sendable (Event) -> Void

    /// - Parameter handler: Called with each event. It may be called from any thread.
    public init(_ handler: @escaping @Sendable (Event) -> Void) {
        self.handler = handler
    }

    func send(_ event: Event) {
        handler(event)
    }
}
