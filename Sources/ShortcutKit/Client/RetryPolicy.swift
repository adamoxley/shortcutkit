import Foundation

/// When and how a client tries a failed request again.
///
/// A client doesn't retry unless it is given a policy, so a caller who counts its requests isn't surprised by extra
/// ones. Pass one in the client's ``Configuration``:
///
/// ```swift
/// let client = ShortcutClient(identity: identity, configuration: Configuration(retry: .standard))
/// ```
///
/// What is retried depends on what is safe to repeat:
/// - **HTTP 429** is retried for every method. The API turned the request away before running it, so repeating it
///   can't run it twice.
/// - **HTTP 500 to 599** and **a failed connection** (a timeout, a dropped connection, a host that can't be reached)
///   are retried for `GET` only. The API may have run a write before it failed, and repeating one could run it twice.
///
/// A task that is cancelled is never retried. Each retry is reported to the ``Observer`` as
/// ``Observer/Event/retry(url:attempt:delay:)``.
public struct RetryPolicy: Sendable, Equatable {
    /// How many times a request is tried again after it first fails. `0` means never.
    public var maximumRetries: Int

    /// How long to wait before the first retry. Each later retry waits twice as long as the one before, up to
    /// ``maximumDelay``, and every wait has jitter so clients that failed together don't retry together.
    public var initialDelay: Duration

    /// The longest to wait for one retry. A `Retry-After` longer than this stops the retrying, so the caller gets the
    /// 429 and its ``RateLimit``.
    public var maximumDelay: Duration

    /// - Parameters:
    ///   - maximumRetries: A negative number counts as `0`.
    ///   - initialDelay: Defaults to half a second.
    ///   - maximumDelay: Defaults to 30 seconds.
    public init(
        maximumRetries: Int = 2,
        initialDelay: Duration = .milliseconds(500),
        maximumDelay: Duration = .seconds(30)
    ) {
        self.maximumRetries = max(0, maximumRetries)
        self.initialDelay = initialDelay
        self.maximumDelay = maximumDelay
    }

    /// Never retries. This is a client's default.
    public static let none = RetryPolicy(maximumRetries: 0)

    /// Two retries, starting at half a second and waiting up to 30 seconds.
    public static let standard = RetryPolicy()

    /// How long to wait before retry number `retry` (1 for the first), or `nil` to give up.
    ///
    /// - Parameters:
    ///   - retry: Which retry this would be.
    ///   - retryAfter: The server's `Retry-After`, when it sent one.
    func delay(forRetry retry: Int, retryAfter: Duration?) -> Duration? {
        guard retry <= maximumRetries else {
            return nil
        }

        if let retryAfter {
            return retryAfter <= maximumDelay ? retryAfter : nil
        }

        let doubled = initialDelay * Double(1 << min(retry - 1, 20))
        let capped = min(doubled, maximumDelay)

        // Half the wait is fixed and half is random, so a retry is never immediate and never lock-stepped.
        return capped * 0.5 + capped * Double.random(in: 0...0.5)
    }
}
