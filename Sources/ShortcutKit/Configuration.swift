import Foundation

/// How a client reaches Shortcut and what it reports.
///
/// Every value has a default, so `Configuration()` is the standard setup. There is deliberately no retry option: a
/// widget and a foreground app have different budgets, so retrying is the caller's choice.
public struct Configuration: Sendable {
    /// The Shortcut API host. The client adds the `api/v4` path itself.
    public var baseURL: URL

    /// How requests reach the network.
    public var transport: any HTTPTransport

    /// The `User-Agent` sent with every request.
    public var userAgent: String

    /// Told about each request, or `nil` to report nothing.
    public var observer: Observer?

    /// - Parameters:
    ///   - baseURL: The API host. Defaults to `https://api.app.shortcut.com`.
    ///   - transport: Defaults to an ephemeral `URLSession`, which keeps no cache or cookies.
    ///   - userAgent: Defaults to `ShortcutKit`.
    ///   - observer: Defaults to none.
    public init(
        baseURL: URL = URL(string: "https://api.app.shortcut.com")!,
        transport: any HTTPTransport = URLSession(configuration: .ephemeral),
        userAgent: String = "ShortcutKit",
        observer: Observer? = nil
    ) {
        self.baseURL = baseURL
        self.transport = transport
        self.userAgent = userAgent
        self.observer = observer
    }
}
