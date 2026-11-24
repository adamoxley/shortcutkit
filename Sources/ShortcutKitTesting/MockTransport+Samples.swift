import Foundation
import ShortcutKit

extension MockTransport.Reply {
    /// A response whose body is `sample`.
    public static func sample(_ sample: Sample, status: Int = 200, headers: [String: String] = [:]) throws -> Self {
        .response(status: status, headers: headers, body: try sample.data)
    }
}

extension MockTransport {
    /// Scripts `sample` as the reply to the requests `matcher` matches.
    ///
    /// ```swift
    /// transport.script(.epics.list, sample: .epicsFirstPage)
    /// ```
    ///
    /// - Throws: If the sample's file cannot be read.
    public func script(
        _ matcher: Matcher,
        sample: Sample,
        status: Int = 200,
        headers: [String: String] = [:],
        times: Int? = nil
    ) throws {
        script(matcher, reply: try .sample(sample, status: status, headers: headers), times: times)
    }
}

extension MockTransport.Matcher {
    /// The requests of epics, whatever the workspace.
    public static var epics: Epics { Epics() }

    /// Matches the routes that belong to epics.
    public struct Epics: Sendable {
        /// `GET /epics`.
        public var list: MockTransport.Matcher { .route("GET", "/epics") }

        /// `GET /epics/{id}`.
        public func get(_ id: Epic.ID) -> MockTransport.Matcher { .route("GET", "/epics/\(id.rawValue)") }

        /// `GET /epics/{id}/stories`.
        public func stories(of id: Epic.ID) -> MockTransport.Matcher { .route("GET", "/epics/\(id.rawValue)/stories") }

        /// `GET /epics/{id}/comments`.
        public func comments(of id: Epic.ID) -> MockTransport.Matcher {
            .route("GET", "/epics/\(id.rawValue)/comments")
        }

        /// `GET /epics/{id}/epic-healths`.
        public func healthUpdates(of id: Epic.ID) -> MockTransport.Matcher {
            .route("GET", "/epics/\(id.rawValue)/epic-healths")
        }

        /// `GET /epic-workflow`.
        public var workflow: MockTransport.Matcher { .route("GET", "/epic-workflow") }

        /// `GET /epic-workflow/states`.
        public var states: MockTransport.Matcher { .route("GET", "/epic-workflow/states") }
    }

    /// A request for `route`, the path after `/api/v4/{workspace}`.
    private static func route(_ method: String, _ route: String) -> MockTransport.Matcher {
        MockTransport.Matcher(method: method) { request in
            let parts = request.url?.path.split(separator: "/", omittingEmptySubsequences: true) ?? []
            return parts.count > 3 && "/" + parts.dropFirst(3).joined(separator: "/") == route
        }
    }
}
