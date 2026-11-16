import Foundation
import ShortcutKit

/// Compares a request with what a test expects, and says in plain words where they differ.
enum RequestMismatches {
    /// What differs between `request` and the expectations that were given. Empty means the request matches.
    ///
    /// A part that is `nil` is not checked. Headers named in `headers` must match, and others are ignored. Any
    /// credential in a header is replaced in the messages, so a message never includes a token.
    static func find(
        in request: URLRequest?,
        method: String?,
        path: String?,
        query: [String: String]?,
        headers: [String: String],
        json: String?
    ) -> [String] {
        guard let request else {
            return ["no request was captured"]
        }

        var mismatches: [String] = []

        if let method, request.httpMethod != method {
            mismatches.append("method: expected \(method), got \(request.httpMethod ?? "none")")
        }

        if let path, request.url?.path != path {
            mismatches.append("path: expected \(path), got \(request.url?.path ?? "none")")
        }

        if let query {
            let actual = queryItems(of: request)

            if actual != query {
                mismatches.append("query: expected \(describe(query)), got \(describe(actual))")
            }
        }

        mismatches += headerMismatches(in: request, expected: headers)

        if let json {
            mismatches += bodyMismatches(in: request, expected: json)
        }

        return mismatches
    }

    private static func queryItems(of request: URLRequest) -> [String: String] {
        let items =
            request.url
            .flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false) }?
            .queryItems ?? []

        return items.reduce(into: [:]) { $0[$1.name] = $1.value ?? "" }
    }

    private static func headerMismatches(in request: URLRequest, expected: [String: String]) -> [String] {
        let actual = request.allHTTPHeaderFields ?? [:]

        return expected.sorted { $0.key < $1.key }.compactMap { name, value in
            let found = actual.first { $0.key.caseInsensitiveCompare(name) == .orderedSame }?.value

            guard found != value else {
                return nil
            }

            let safeExpected = Redaction.redactedHeaders([name: value])[name] ?? value
            let safeFound = found.map { Redaction.redactedHeaders([name: $0])[name] ?? $0 }

            return "header \(name): expected \(safeExpected), got \(safeFound ?? "none")"
        }
    }

    private static func bodyMismatches(in request: URLRequest, expected: String) -> [String] {
        guard let body = request.httpBody else {
            return ["body: expected \(expected), but the request had no body"]
        }

        guard
            let expectedObject = try? JSONSerialization.jsonObject(
                with: Data(expected.utf8), options: .fragmentsAllowed)
        else {
            return ["body: the expected JSON is not valid JSON: \(expected)"]
        }

        guard let actualObject = try? JSONSerialization.jsonObject(with: body, options: .fragmentsAllowed) else {
            return ["body: expected JSON \(canonical(expectedObject)), but the body is not JSON"]
        }

        guard (expectedObject as AnyObject).isEqual(actualObject) else {
            return ["body: expected \(canonical(expectedObject)), got \(canonical(actualObject))"]
        }

        return []
    }

    private static func canonical(_ object: Any) -> String {
        let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .fragmentsAllowed])
        return data.flatMap { String(data: $0, encoding: .utf8) } ?? "\(object)"
    }

    private static func describe(_ query: [String: String]) -> String {
        query.isEmpty
            ? "no query" : query.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: "&")
    }
}
