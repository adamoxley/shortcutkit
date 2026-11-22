import Foundation
import ShortcutKit
import Synchronization

/// A transport that answers from a script, so code built on ShortcutKit runs in tests without a network.
///
/// Script what each request should get with ``script(_:reply:times:)``, build a client with the transport, and read
/// back what was sent with ``requests``. A request nothing in the script matches throws ``UnscriptedRequest``, so the
/// code under test fails instead of getting some default answer.
///
/// ```swift
/// let transport = MockTransport()
/// transport.script(.init(method: "GET", path: "/api/v4/acme/epics"), reply: .json(#"{"entities":[]}"#))
///
/// let client = ShortcutClient(
///     identity: Identity(token: "token", workspace: "acme"),
///     configuration: Configuration(transport: transport)
/// )
/// ```
public final class MockTransport: HTTPTransport, Sendable {
    /// Which requests a scripted reply is for. A request must satisfy every part that is set.
    public struct Matcher: Sendable {
        let method: String?
        let path: String?
        let predicate: (@Sendable (URLRequest) -> Bool)?

        /// - Parameters:
        ///   - method: The HTTP method, such as `GET`. `nil` matches any.
        ///   - path: The full URL path, such as `/api/v4/acme/epics`. `nil` matches any.
        ///   - predicate: Any further condition, for example on the query. `nil` adds none.
        public init(
            method: String? = nil,
            path: String? = nil,
            where predicate: (@Sendable (URLRequest) -> Bool)? = nil
        ) {
            self.method = method
            self.path = path
            self.predicate = predicate
        }

        func matches(_ request: URLRequest) -> Bool {
            if let method, request.httpMethod != method {
                return false
            }

            if let path, request.url?.path != path {
                return false
            }

            return predicate?(request) ?? true
        }
    }

    /// What a matching request gets back.
    public enum Reply: Sendable {
        /// A response with this status, headers and body.
        case response(status: Int, headers: [String: String], body: Data)

        /// The request fails with this error before any response arrives.
        case failure(any Error)

        /// A response whose body is `json`.
        public static func json(_ json: String, status: Int = 200, headers: [String: String] = [:]) -> Reply {
            .response(status: status, headers: headers, body: Data(json.utf8))
        }

        /// A response with no body, such as a `204`.
        public static func empty(status: Int = 204, headers: [String: String] = [:]) -> Reply {
            .response(status: status, headers: headers, body: Data())
        }
    }

    /// Thrown for a request nothing in the script matches.
    public struct UnscriptedRequest: Error, CustomStringConvertible {
        public let description: String
    }

    private struct Entry {
        let matcher: Matcher
        let reply: Reply
        var remaining: Int?
    }

    private struct State {
        var entries: [Entry] = []
        var requests: [URLRequest] = []
    }

    private let state = Mutex(State())
    private let report: @Sendable (String) -> Void

    /// - Parameter onUnscriptedRequest: Told, with a description, of each request nothing in the script matches, before
    ///   ``UnscriptedRequest`` is thrown. Use it to fail a test when the code under test swallows the error.
    public init(onUnscriptedRequest: @escaping @Sendable (String) -> Void = { _ in }) {
        report = onUnscriptedRequest
    }

    /// Adds a scripted reply. The first entry that matches a request and has uses left answers it.
    ///
    /// - Parameters:
    ///   - matcher: Which requests the reply is for.
    ///   - reply: What they get back.
    ///   - times: How many requests it answers, or `nil` for any number.
    public func script(_ matcher: Matcher, reply: Reply, times: Int? = nil) {
        state.withLock { $0.entries.append(Entry(matcher: matcher, reply: reply, remaining: times)) }
    }

    /// Every request received, in the order it arrived, including any that nothing in the script matched.
    public var requests: [URLRequest] {
        state.withLock { $0.requests }
    }

    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        let reply = state.withLock { state -> Reply? in
            state.requests.append(request)

            guard
                let index = state.entries.firstIndex(where: { entry in
                    entry.matcher.matches(request) && (entry.remaining ?? 1) > 0
                })
            else {
                return nil
            }

            if let remaining = state.entries[index].remaining {
                state.entries[index].remaining = remaining - 1
            }

            return state.entries[index].reply
        }

        guard let reply else {
            let description = "MockTransport received an unscripted request: \(Self.summary(of: request))"
            report(description)
            throw UnscriptedRequest(description: description)
        }

        switch reply {
        case .failure(let error):
            throw error
        case .response(let status, let headers, let body):
            guard
                let url = request.url,
                let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: headers)
            else {
                throw URLError(.badURL)
            }

            return (body, response)
        }
    }

    private static func summary(of request: URLRequest) -> String {
        let method = request.httpMethod ?? "GET"
        let url = request.url.map { $0.path + ($0.query.map { "?\($0)" } ?? "") } ?? "(no URL)"
        return "\(method) \(url)"
    }
}
