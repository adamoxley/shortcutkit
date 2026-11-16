import Foundation
import ShortcutKit
import Synchronization
import Testing

/// A transport for tests that answers from a script, so code built on the SDK runs without a network.
///
/// Script what each request should get with `script(_:reply:times:)`, build a client with it as the transport, and
/// read back what was sent with `requests`. A request nothing in the script matches fails the test loudly, instead
/// of getting some default.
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
final class MockTransport: HTTPTransport, Sendable {
    /// Which requests a scripted reply is for. A request must satisfy every part that is set.
    struct Matcher: Sendable {
        let method: String?
        let path: String?
        let predicate: (@Sendable (URLRequest) -> Bool)?

        /// - Parameters:
        ///   - method: The HTTP method, such as `GET`. `nil` matches any.
        ///   - path: The full URL path, such as `/api/v4/acme/epics`. `nil` matches any.
        ///   - predicate: Any further condition, for example on the query. `nil` adds none.
        init(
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
    enum Reply: Sendable {
        /// A response with this status, headers and body.
        case response(status: Int, headers: [String: String], body: Data)

        /// The request fails with this error before any response arrives.
        case failure(any Error)

        /// A response whose body is `json`.
        static func json(_ json: String, status: Int = 200, headers: [String: String] = [:]) -> Reply {
            .response(status: status, headers: headers, body: Data(json.utf8))
        }

        /// A response with no body, such as a `204`.
        static func empty(status: Int = 204, headers: [String: String] = [:]) -> Reply {
            .response(status: status, headers: headers, body: Data())
        }
    }

    /// Thrown, after failing the test, for a request nothing in the script matches.
    struct UnscriptedRequest: Error, CustomStringConvertible {
        let description: String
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

    /// - Parameter report: Told of each request nothing in the script matches. By default it fails the running test.
    init(report: @escaping @Sendable (String) -> Void = { Issue.record(Comment(rawValue: $0)) }) {
        self.report = report
    }

    /// Adds a scripted reply. The first entry that matches a request and has uses left answers it.
    ///
    /// - Parameters:
    ///   - matcher: Which requests the reply is for.
    ///   - reply: What they get back.
    ///   - times: How many requests it answers, or `nil` for any number.
    func script(_ matcher: Matcher, reply: Reply, times: Int? = nil) {
        state.withLock { $0.entries.append(Entry(matcher: matcher, reply: reply, remaining: times)) }
    }

    /// Every request received, in the order it arrived.
    var requests: [URLRequest] {
        state.withLock { $0.requests }
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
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
                throw HTTPClientError.invalidURL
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
