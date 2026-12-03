import Foundation

/// The one place that decides what counts as a credential in anything the SDK might show.
package enum Redaction {
    package static let replacement = "[redacted]"

    /// Header names whose values are credentials, in lower case.
    private static let sensitiveHeaders: Set<String> = [
        "authorization", "proxy-authorization", "cookie", "set-cookie", "x-api-key",
    ]

    /// `text` with `token`, anything shaped like a bearer credential, and long token-like runs replaced.
    package static func redact(_ text: String, token: String) -> String {
        var result = text

        if !token.isEmpty {
            result = result.replacingOccurrences(of: token, with: replacement)
        }

        for pattern in patterns {
            result = result.replacingOccurrences(of: pattern, with: replacement, options: .regularExpression)
        }

        return result
    }

    /// `headers` with the value of every credential header replaced.
    package static func redactedHeaders(_ headers: [String: String]) -> [String: String] {
        headers.reduce(into: [:]) { result, header in
            result[header.key] = sensitiveHeaders.contains(header.key.lowercased()) ? replacement : header.value
        }
    }

    private static let uuid = #"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"#

    /// A `Bearer` credential and any run of 32 or more token characters, except a UUID on its own. An id is not a
    /// credential, and a message that names the id it rejects is no use without it. The token the client holds is
    /// replaced wherever it appears, whatever its shape, so a token that is itself a UUID is still removed.
    private static let patterns = [
        #"(?i)\bBearer\s+[A-Za-z0-9._~+/=-]+"#,
        #"\b(?!\#(uuid)(?![A-Za-z0-9_-]))[A-Za-z0-9_-]{32,}\b"#,
    ]
}
