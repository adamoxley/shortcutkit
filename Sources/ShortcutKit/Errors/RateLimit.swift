import Foundation

/// What the API said about when to try again after rejecting a request for being too frequent.
///
/// A client doesn't retry unless it is given a ``RetryPolicy``. With one, a 429 is retried for every request, a write
/// included, because the API turned it away before running it, and it waits for `retryAfter` when the response had
/// one. A `retryAfter` longer than the policy's maximum delay ends the retrying, and the caller gets this value.
public struct RateLimit: Sendable, Equatable {
    /// How long to wait before trying again, or `nil` when the response did not say.
    ///
    /// This is read from the standard `Retry-After` header, in seconds. The V4 spec declares no response headers and
    /// no 429 for entity endpoints, so that header is unverified for them until a live response is recorded.
    public let retryAfter: Duration?

    public init(retryAfter: Duration?) {
        self.retryAfter = retryAfter
    }
}
