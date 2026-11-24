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

        /// A failed request is about to be sent again, after `delay`. `attempt` counts the retries, so it is 1 for the
        /// first. The failure that caused it has already been reported as ``response(url:status:)`` or
        /// ``failure(url:)``.
        case retry(url: URL, attempt: Int, delay: Duration)

        /// A field of a response had an unexpected type and was left out, so it reads as missing. It names the type
        /// that was expected and where the field is, and never the field's value.
        case fieldDropped(type: String, keyPath: String)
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
