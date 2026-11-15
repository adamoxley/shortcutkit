import Foundation

/// What the API said about when to try again after rejecting a request for being too frequent.
///
/// The SDK never retries, including a write. A widget and a foreground app have different budgets, so whether and when
/// to try again is the caller's decision.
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
