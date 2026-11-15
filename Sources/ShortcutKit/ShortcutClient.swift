import Foundation
import Transport

/// A client bound to one immutable ``Identity``.
///
/// Every request carries that identity's token and workspace. A new sign-in is a new identity and so a new client,
/// and two clients never share state.
public struct ShortcutClient: Sendable {
    /// The identity every request from this client is made with.
    public let identity: Identity

    let http: HTTPClient

    /// Creates a client that talks to Shortcut with `identity`.
    public init(identity: Identity) {
        self.init(identity: identity, session: URLSession.shared)
    }

    package init(identity: Identity, session: any HTTPSessioning) {
        self.identity = identity
        http = HTTPClient(
            baseURL: Self.apiRoot,
            tokenProvider: { "Bearer \(identity.token)" },
            pathPrefixProvider: { identity.workspace },
            session: session
        )
    }

    package func perform<R: APIRequest>(_ request: R) async throws -> R.Response where R.Response: Decodable {
        try await http.perform(request)
    }

    package func perform<R: APIRequest>(_ request: R) async throws where R.Response == Void {
        try await http.perform(request)
    }

    private static let apiRoot = URL(string: "https://api.app.shortcut.com/api/v4")!
}
