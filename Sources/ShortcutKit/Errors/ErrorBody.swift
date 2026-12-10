import Foundation

/// Reads the structured parts of an error body, in a form that is safe to show.
enum ErrorBody {
    /// The longest reason kept, in characters.
    private static let maximumReasonLength = 256

    /// The rejected fields in the body's `errors` object, sorted by name, or `nil` when there are none.
    ///
    /// The API names each field and describes what it expected as nested arrays, for example
    /// `{"limit":["not",["An integer between 1 and 100",-1]]}`. The reason is what was expected, and never the value
    /// that was sent. A shape that isn't recognised gives a field with no reason.
    static func fields(from body: Data, token: String) -> [ShortcutError.Field]? {
        guard
            let object = json(body),
            let errors = object["errors"] as? [String: Any],
            !errors.isEmpty
        else {
            return nil
        }

        return errors.keys.sorted().map { name in
            ShortcutError.Field(
                name: Redaction.redact(name, token: token),
                reason: reason(in: errors[name]).map { safe($0, token: token) }
            )
        }
    }

    /// Why a 403 was returned, when the body is one of the two the spec declares.
    ///
    /// `DisabledFeatureError` is `{feature_tag, message}`. `UnusableEntitlementError` is
    /// `{reason_tag: "entitlement-violation", entitlement_tag, message}`, with a tag of 1 to 63 characters.
    static func restriction(from body: Data) -> ShortcutError.Restriction? {
        guard let object = json(body) else {
            return nil
        }

        if let tag = nonEmpty(object["feature_tag"]) {
            return .featureDisabled(tag: tag)
        }

        if object["reason_tag"] as? String == "entitlement-violation",
            let tag = nonEmpty(object["entitlement_tag"], maximumLength: 63)
        {
            return .entitlement(tag: tag)
        }

        return nil
    }

    private static func json(_ body: Data) -> [String: Any]? {
        (try? JSONSerialization.jsonObject(with: body)) as? [String: Any]
    }

    private static func nonEmpty(_ value: Any?, maximumLength: Int = 256) -> String? {
        guard let text = value as? String, !text.isEmpty, text.count <= maximumLength else {
            return nil
        }

        return text
    }

    /// What the API expected of a field: `["not", [expected, actual]]`, where `expected` is a description or a list of
    /// allowed values. The actual value is never read.
    private static func reason(in value: Any?) -> String? {
        if let text = value as? String {
            return text
        }

        guard
            let parts = value as? [Any],
            parts.first as? String == "not",
            parts.count == 2,
            let detail = parts[1] as? [Any],
            let expected = detail.first
        else {
            return nil
        }

        if let text = expected as? String {
            return text
        }

        if let allowed = expected as? [String], !allowed.isEmpty {
            return "must be one of \(allowed.joined(separator: ", "))"
        }

        return nil
    }

    private static func safe(_ text: String, token: String) -> String {
        let redacted = Redaction.redact(text, token: token).trimmingCharacters(in: .whitespacesAndNewlines)

        guard redacted.count > maximumReasonLength else {
            return redacted
        }

        return String(redacted.prefix(maximumReasonLength)) + "…"
    }
}
