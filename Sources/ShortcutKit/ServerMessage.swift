import Foundation
import Transport

/// Reads the human-readable message out of an error body, in a form that is safe to show.
enum ServerMessage {
    /// The longest message kept, in characters. The V4 spec caps the `message` of an entitlement error at 256, so a
    /// message the server documents as valid is never cut.
    static let maximumLength = 256

    /// The body's top-level `message` string, redacted and truncated, or `nil` if there is none.
    ///
    /// The V4 spec declares a `message` only on some errors (403 and the agent-session endpoints) and an empty object
    /// for the 400, 404 and 422 of the entity endpoints, so a missing message is normal. A cut message ends in `…`.
    /// The raw body is never returned.
    static func extract(from body: Data, token: String) -> String? {
        guard
            let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
            let message = object["message"] as? String
        else {
            return nil
        }

        let safe = Redaction
            .redact(message, token: token)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !safe.isEmpty else {
            return nil
        }

        guard safe.count > maximumLength else {
            return safe
        }

        return String(safe.prefix(maximumLength)) + "…"
    }
}
