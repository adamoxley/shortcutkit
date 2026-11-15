import Foundation

/// The one place that decides what counts as a credential in text the SDK might show.
enum Redaction {
    static let replacement = "[redacted]"

    /// `text` with `token`, anything shaped like a bearer credential, and long token-like runs replaced.
    static func redact(_ text: String, token: String) -> String {
        var result = text

        if !token.isEmpty {
            result = result.replacingOccurrences(of: token, with: replacement)
        }

        for pattern in patterns {
            result = result.replacingOccurrences(of: pattern, with: replacement, options: .regularExpression)
        }

        return result
    }

    /// A `Bearer` credential, a UUID (Shortcut tokens are UUIDs) and any run of 32 or more token characters.
    private static let patterns = [
        #"(?i)\bBearer\s+[A-Za-z0-9._~+/=-]+"#,
        #"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b"#,
        #"\b[A-Za-z0-9_-]{32,}\b"#
    ]
}
