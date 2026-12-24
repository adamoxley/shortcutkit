import Foundation

/// Every way a call can fail, except being cancelled.
///
/// Cancellation is Swift's `CancellationError`, never a case here. The SDK takes no action on any error: it does not
/// sign out or store anything, so what to do is up to the caller. It retries only when the client's ``Configuration``
/// has a ``RetryPolicy``, and an error is what is left once the retries are used up.
public enum ShortcutError: Error, Sendable, Equatable, CustomStringConvertible {
    /// What the API answered with. Present on an error that came from an HTTP response.
    public struct Response: Sendable, Equatable {
        /// The HTTP method of the request that was answered, such as `GET`.
        public let method: String

        /// The path of that request, such as `/api/v4/stories/12`. It never includes the query, a header or the token.
        public let path: String

        /// The HTTP status code.
        public let status: Int

        /// The server's message, made safe to show: any token or credential-like text is redacted, and it is
        /// truncated. It is never the raw body, a header or the request URL. `nil` when the response had none.
        public let message: String?

        /// Why a 403 was returned, when the API said. `nil` for any other status, and for a 403 that is a plain
        /// permission failure.
        public let restriction: Restriction?

        public init(method: String, path: String, status: Int, message: String?, restriction: Restriction? = nil) {
            self.method = method
            self.path = path
            self.status = status
            self.message = message
            self.restriction = restriction
        }
    }

    /// Why a request was refused although the token is valid.
    public enum Restriction: Sendable, Equatable {
        /// The workspace has switched off a feature, such as `docs`. A caller can tell this apart from a permission
        /// failure and stop asking for it.
        case featureDisabled(tag: String)

        /// The workspace's plan doesn't allow the action.
        case entitlement(tag: String)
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
    ///
    /// ``Response/restriction`` says when the cause is a disabled feature or the workspace's plan.
    case forbidden(Response)

    /// The thing asked for does not exist (HTTP 404).
    case notFound(Response)

    /// The request was valid and the token may make it, and the thing it changes is in a state that refuses it
    /// (HTTP 409). A write that names a version or a turn that is out of date is one example, and a key that was
    /// already used with a different body is another.
    ///
    /// ``Response/message`` says which. A request that fails this way fails again until the caller has read the
    /// current state and decided what to send.
    case conflict(Response)

    /// The request was rejected as invalid (HTTP 400 or 422), or caught as invalid before it was sent.
    ///
    /// `fields` names the rejected fields when they are known, with what the API expected of each as the reason. It is
    /// `nil` when the API named none. `response` is present only when the API answered.
    case validation(fields: [Field]?, response: Response?)

    /// Too many requests (HTTP 429). The ``RateLimit`` says when to try again, if the response did. A ``RetryPolicy``
    /// retries it for you.
    case rateLimited(RateLimit, response: Response)

    /// The server failed (HTTP 5xx).
    case server(Response)

    /// An HTTP status with no other case, for example an unlisted 4xx.
    case unexpected(Response)

    /// The request failed before a response arrived. `summary` is a short, safe description of the type of failure,
    /// never the underlying system error text.
    case transport(summary: String)

    /// The response could not be decoded. `location` says where, as a type and key path, and never includes the
    /// payload.
    case decoding(location: String)

    /// A short description that never includes a token. The message in a response was already made safe.
    public var description: String {
        switch self {
        case .unauthorized(let identity, let response):
            "unauthorized for \(identity)\(Self.text(of: response))"
        case .forbidden(let response):
            "forbidden\(Self.text(of: response))"
        case .notFound(let response):
            "not found\(Self.text(of: response))"
        case .conflict(let response):
            "conflict\(Self.text(of: response))"
        case .validation(let fields, let response):
            "invalid request\(fields.map { " (\($0.map(\.name).joined(separator: ", ")))" } ?? "")"
                + (response.map(Self.text(of:)) ?? "")
        case .rateLimited(_, let response):
            "rate limited\(Self.text(of: response))"
        case .server(let response):
            "server error\(Self.text(of: response))"
        case .unexpected(let response):
            "unexpected response\(Self.text(of: response))"
        case .transport(let summary):
            "transport failure: \(summary)"
        case .decoding(let location):
            "decoding failure: \(location)"
        }
    }

    private static func text(of response: Response) -> String {
        let message = response.message.map { ": \($0)" } ?? ""
        return " (\(response.method) \(response.path), HTTP \(response.status))\(message)"
    }
}
