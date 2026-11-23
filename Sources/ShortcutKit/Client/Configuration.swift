import Foundation

/// How a client reaches Shortcut and what it reports.
///
/// Every value has a default, so `Configuration()` is the standard setup. A client doesn't retry a failed request unless
/// it is given a ``RetryPolicy``, because how much request budget a caller has varies.
public struct Configuration: Sendable {
    /// The Shortcut API host. The client adds the `api/v4` path itself.
    public var baseURL: URL

    /// How requests reach the network.
    public var transport: any HTTPTransport

    /// The `User-Agent` sent with every request.
    public var userAgent: String

    /// Told about each request, or `nil` to report nothing.
    public var observer: Observer?

    /// When a failed request is tried again. A client never retries by default.
    public var retry: RetryPolicy

    /// - Parameters:
    ///   - baseURL: The API host. Defaults to `https://api.app.shortcut.com`.
    ///   - transport: Defaults to an ephemeral `URLSession`, which keeps no cache or cookies.
    ///   - userAgent: Defaults to `ShortcutKit`.
    ///   - observer: Defaults to none.
    ///   - retry: Defaults to ``RetryPolicy/none``.
    public init(
        baseURL: URL = URL(string: "https://api.app.shortcut.com")!,
        transport: any HTTPTransport = URLSession(configuration: .ephemeral),
        userAgent: String = "ShortcutKit",
        observer: Observer? = nil,
        retry: RetryPolicy = .none
    ) {
        self.baseURL = baseURL
        self.transport = transport
        self.userAgent = userAgent
        self.observer = observer
        self.retry = retry
    }
}
