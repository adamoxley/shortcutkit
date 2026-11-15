import Foundation

/// Every way a call can fail, except being cancelled.
///
/// Cancellation is Swift's `CancellationError`, never a case here. The SDK takes no action on any error: it does not
/// retry, sign out or store anything, so what to do is up to the caller.
public enum ShortcutError: Error, Sendable, Equatable {
    /// What the API answered with. Present on an error that came from an HTTP response.
    public struct Response: Sendable, Equatable {
        /// The HTTP status code.
        public let status: Int

        /// The server's message, made safe to show: any token or credential-like text is redacted, and it is
        /// truncated. It is never the raw body, a header or the request URL. `nil` when the response had none.
        public let message: String?

        public init(status: Int, message: String?) {
            self.status = status
            self.message = message
        }
    }

    /// A rejected field of a request.
    public struct Field: Sendable, Equatable {
        /// The field's name as the API names it.
        public let name: String

        /// Why it was rejected, if known.
        public let reason: String?

        public init(name: String, reason: String? = nil) {
            self.name = name
            self.reason = reason
        }
    }

    /// The API rejected the credentials (HTTP 401). `identity` says which identity was rejected, without exposing the
    /// token.
    case unauthorized(identity: Identity.ID, response: Response)

    /// The token is valid but not permitted here (HTTP 403). It is not a rejected credential.
    case forbidden(Response)

    /// The thing asked for does not exist (HTTP 404).
    case notFound(Response)

    /// The request was rejected as invalid (HTTP 400 or 422), or caught as invalid before it was sent.
    ///
    /// `fields` names the rejected fields when they are known, and `response` is present only when the API answered.
    case validation(fields: [Field]?, response: Response?)

    /// Too many requests (HTTP 429). The ``RateLimit`` says when to try again, if the response did. The SDK never retries.
    case rateLimited(RateLimit, response: Response)

    /// The server failed (HTTP 5xx).
    case server(Response)

    /// An HTTP status with no other case, for example an unlisted 4xx.
    case unexpected(Response)

    /// The request failed before a response arrived. `summary` is a short, safe description of the kind of failure,
    /// never the underlying system error text.
    case transport(summary: String)

    /// The response could not be decoded. `location` says where, as a type and key path, and never includes the
    /// payload.
    case decoding(location: String)
}
