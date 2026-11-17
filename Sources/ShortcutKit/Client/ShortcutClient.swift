import Foundation

/// A client bound to one immutable ``Identity``.
///
/// Every request carries that identity's token and workspace. A new sign-in is a new identity and so a new client,
/// and two clients never share state.
public struct ShortcutClient: Sendable, CustomStringConvertible, CustomReflectable {
    /// The identity every request from this client is made with.
    public let identity: Identity

    let http: HTTPClient
    private let errors: ErrorMapper
    private let observer: Observer?

    /// Creates a client that talks to Shortcut with `identity`.
    ///
    /// - Parameters:
    ///   - identity: The token and workspace every request is made with.
    ///   - configuration: How requests are sent and observed. Defaults to the standard configuration.
    public init(identity: Identity, configuration: Configuration = Configuration()) {
        self.identity = identity
        errors = ErrorMapper(identity: identity)
        observer = configuration.observer
        http = HTTPClient(
            baseURL: configuration.baseURL.appending(path: "api/v4"),
            authorization: "Bearer \(identity.token)",
            pathPrefix: identity.workspace,
            session: ConfiguredSession(
                transport: configuration.transport,
                userAgent: configuration.userAgent,
                observer: configuration.observer
            ),
            decoder: ResponseDecoder.make()
        )
    }

    public var description: String {
        "ShortcutClient(identity: \(identity))"
    }

    /// What `dump` shows: the identity, which is itself redacted, and nothing that holds the token.
    public var customMirror: Mirror {
        Mirror(self, children: ["identity": identity], displayStyle: .struct)
    }

    /// Hands each field dropped during a decode to the observer.
    private var dropSink: @Sendable (DroppedField) -> Void {
        { [observer] drop in
            observer?.send(.fieldDropped(type: drop.type, keyPath: drop.keyPath, reason: drop.reason))
        }
    }

    package func perform<R: APIRequest>(_ request: R) async throws -> R.Response where R.Response: Decodable {
        do {
            return try await RequestedFields.$current.withValue(request.requestedFields) {
                try await DropReport.$sink.withValue(dropSink) {
                    try await http.perform(request)
                }
            }
        } catch {
            throw errors.map(error)
        }
    }

    package func perform<R: APIRequest>(_ request: R) async throws where R.Response == Void {
        do {
            try await RequestedFields.$current.withValue(request.requestedFields) {
                try await DropReport.$sink.withValue(dropSink) {
                    try await http.perform(request)
                }
            }
        } catch {
            throw errors.map(error)
        }
    }
}
