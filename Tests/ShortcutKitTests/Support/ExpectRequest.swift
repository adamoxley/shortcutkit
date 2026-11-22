import Foundation
import ShortcutKitTesting
import Testing

/// Checks what a request sent, and fails the test with a readable message for each difference.
///
/// Only the parts you give are checked. A failure says what was expected and what the request had. Any credential in
/// a header is replaced in the message, so it never includes a token.
///
/// ```swift
/// expectRequest(
///     transport.requests.first,
///     method: "PATCH",
///     path: "/api/v4/acme/epics/12",
///     query: ["fields": "id,name"],
///     headers: ["Content-Type": "application/json"],
///     json: #"{"name":"New name"}"#
/// )
/// ```
///
/// - Parameters:
///   - request: The request to check, for example one recorded by `MockTransport`. `nil` fails.
///   - method: The HTTP method, such as `PATCH`.
///   - path: The full URL path, such as `/api/v4/acme/epics/12`.
///   - query: Every query item the request must have, as name and value, and no others.
///   - headers: Headers that must match. Names are compared ignoring case, and other headers are ignored.
///   - json: The JSON body the request must have. Key order and whitespace do not matter.
///   - report: Told of each difference. By default it fails the running test.
func expectRequest(
    _ request: URLRequest?,
    method: String? = nil,
    path: String? = nil,
    query: [String: String]? = nil,
    headers: [String: String] = [:],
    json: String? = nil,
    sourceLocation: SourceLocation = #_sourceLocation,
    report: (String, SourceLocation) -> Void = { Issue.record(Comment(rawValue: $0), sourceLocation: $1) }
) {
    let mismatches = RequestMismatches.find(
        in: request,
        method: method,
        path: path,
        query: query,
        headers: headers,
        json: json
    )

    for mismatch in mismatches {
        report(mismatch, sourceLocation)
    }
}
