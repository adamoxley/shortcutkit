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

        /// A field of a response was not what was asked for, so it reads as missing. It names the type that was expected,
        /// where the field is and why it was left out, and never the field's value.
        case fieldDropped(type: String, keyPath: String, reason: DropReason)
    }

    /// Why a field of a response was left out.
    public enum DropReason: Sendable, Equatable {
        /// The field was asked for and the response does not have it.
        case missing

        /// The field was asked for and is null, although the API does not allow null for it.
        case null

        /// The field has a value of an unexpected type, such as a number where a string was expected.
        case invalidType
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
