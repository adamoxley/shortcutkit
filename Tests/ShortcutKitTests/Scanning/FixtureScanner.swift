import Foundation

/// Looks through recorded fixtures for anything that must not be committed: a credential, a real identifier, an email
/// address or a real workspace. A finding names the type and shows only a masked excerpt, so a test log never repeats a
/// real secret.
enum FixtureScanner {
    /// The only workspace slug a fixture may contain.
    static let placeholderWorkspace = "acme"

    /// Email domains reserved for examples.
    static let allowedEmailDomains: Set<String> = ["example.test", "example.com", "example.org"]

    /// An invented UUID, as the recording guide asks: `00000000-0000-4000-8000-` and twelve hex digits.
    static let placeholderUUID = #"^00000000-0000-4000-8000-[0-9a-fA-F]{12}$"#

    /// What is wrong with `text`, one line per finding. Empty means it is safe to commit.
    static func findings(in text: String) -> [String] {
        var findings: [String] = []

        for uuid in matches(
            #"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b"#, in: text)
        where uuid.range(of: placeholderUUID, options: .regularExpression) == nil {
            findings.append("a real-looking UUID or token (\(masked(uuid)))")
        }

        for credential in matches(#"(?i)\bBearer\s+[A-Za-z0-9._~+/=-]+"#, in: text) {
            findings.append("a bearer credential (\(masked(credential)))")
        }

        for value in matches(secretKeyPattern, in: text, group: 2) where !value.isEmpty {
            findings.append("a value under a secret-looking key (\(masked(value)))")
        }

        for email in matches(#"[A-Za-z0-9._%+-]+@([A-Za-z0-9.-]+\.[A-Za-z]{2,})"#, in: text, group: 1)
        where !allowedEmailDomains.contains(email.lowercased()) {
            findings.append("an email address at \(email)")
        }

        for slug in workspaceSlugs(in: text) where slug != placeholderWorkspace {
            findings.append("a workspace slug other than \"\(placeholderWorkspace)\" (\(slug))")
        }

        return findings
    }

    /// Every fixture file under `Fixtures` in the test target.
    static func fixtureFiles() throws -> [URL] {
        let directory = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // Scanning
            .deletingLastPathComponent()  // ShortcutKitTests
            .appending(path: "Fixtures")
        // The samples ShortcutKitTesting ships are fixtures too, and are held to the same rules.
        let samples =
            directory
            .deletingLastPathComponent()  // Tests/ShortcutKitTests
            .deletingLastPathComponent()  // Tests
            .deletingLastPathComponent()  // the package
            .appending(path: "Sources/ShortcutKitTesting/Samples")

        return [directory, samples].flatMap { root in
            let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)
            return (enumerator?.allObjects as? [URL] ?? []).filter { $0.pathExtension == "json" }
        }
    }

    private static let secretKeyPattern =
        #"(?i)"(token|api_token|apitoken|api_key|apikey|password|secret|authorization)"\s*:\s*"([^"]*)""#

    private static func workspaceSlugs(in text: String) -> [String] {
        matches(#"(?<![\w.-])app\.shortcut\.com/([^/"\s?]+)/"#, in: text, group: 1)
            + matches(#"/api/v4/([^/"\s?]+)/"#, in: text, group: 1)
            + matches(#""slug"\s*:\s*"([^"]+)""#, in: text, group: 1)
    }

    private static func matches(_ pattern: String, in text: String, group: Int = 0) -> [String] {
        let regex = try! NSRegularExpression(pattern: pattern)
        let range = NSRange(text.startIndex..., in: text)

        return regex.matches(in: text, range: range).compactMap { match in
            Range(match.range(at: group), in: text).map { String(text[$0]) }
        }
    }

    private static func masked(_ value: String) -> String {
        "\(value.prefix(4))…"
    }
}
