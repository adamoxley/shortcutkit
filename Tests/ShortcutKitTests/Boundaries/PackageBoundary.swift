import Foundation

/// Reads the package's own sources and manifest, so its boundaries are checked by `swift test` and not by convention.
enum PackageBoundary {
    /// Modules a target may import. Anything else, including UI frameworks and other packages, is a violation.
    static let allowedImports: [String: Set<String>] = [
        "ShortcutKit": ["Foundation", "HTTPTypes", "HTTPTypesFoundation"]
    ]

    /// UI frameworks, which must not appear in package code at all, so the SDK stays free of any UI.
    static let forbiddenNames = ["SwiftUI", "UIKit", "AppKit", "WidgetKit"]

    /// Storage APIs the SDK must not use, since it holds a token only in memory and never persists anything.
    static let storageNames = ["UserDefaults", "SecItem", "Keychain", "FileManager"]

    /// Names that would add a retry option. Retrying is the caller's choice, so the SDK offers none.
    static let retryOptionNames = ["retries", "retryCount", "maxRetries", "retryPolicy", "retryLimit"]

    /// The only external dependency the manifest may declare.
    static let allowedDependency = "github.com/apple/swift-http-types"

    /// The package directory, found from this file so the tests run from any working directory.
    static let packageRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()  // Boundaries
        .deletingLastPathComponent()  // ShortcutKitTests
        .deletingLastPathComponent()  // Tests
        .deletingLastPathComponent()  // ShortcutKit

    static func sourceFiles(ofTarget target: String) throws -> [URL] {
        let directory = packageRoot.appending(path: "Sources/\(target)")
        let enumerator = FileManager.default.enumerator(at: directory, includingPropertiesForKeys: nil)
        return (enumerator?.allObjects as? [URL] ?? []).filter { $0.pathExtension == "swift" }
    }

    static func manifest() throws -> String {
        try String(contentsOf: packageRoot.appending(path: "Package.swift"), encoding: .utf8)
    }

    /// The source with `//` comment lines removed, since comments may name a UI framework or say "public".
    static func codeLines(of source: String) -> [String] {
        source
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map(String.init)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
    }

    static func importedModules(in source: String) -> [String] {
        let pattern = #"^\s*(?:(?:@[A-Za-z_]+(?:\([^)]*\))?|public|internal|package|private|fileprivate)\s+)*"#
            + #"import\s+(?:(?:struct|class|enum|protocol|typealias|func|var|let)\s+)?([A-Za-z_][A-Za-z0-9_]*)"#
        let regex = try! NSRegularExpression(pattern: pattern)

        return codeLines(of: source).compactMap { line in
            let range = NSRange(line.startIndex..., in: line)

            guard let match = regex.firstMatch(in: line, range: range),
                  let module = Range(match.range(at: 1), in: line) else {
                return nil
            }

            return String(line[module])
        }
    }

    static func disallowedImports(in source: String, allowed: Set<String>) -> [String] {
        importedModules(in: source).filter { !allowed.contains($0) }
    }

    static func forbiddenReferences(in source: String) -> [String] {
        let code = codeLines(of: source).joined(separator: "\n")

        return forbiddenNames.filter { name in
            code.range(of: #"\b\#(name)\b"#, options: .regularExpression) != nil
        }
    }

    static func storageReferences(in source: String) -> [String] {
        let code = codeLines(of: source).joined(separator: "\n")

        return storageNames.filter { name in
            code.range(of: #"\b\#(name)\b"#, options: .regularExpression) != nil
        }
    }

    static func retryOptions(in source: String) -> [String] {
        let code = codeLines(of: source).joined(separator: "\n")

        return retryOptionNames.filter { name in
            code.range(of: #"\b\#(name)\b"#, options: .regularExpression) != nil
        }
    }

    /// Enum cases named for cancellation. Being cancelled is Swift's `CancellationError`, never an SDK error case.
    static func cancellationCases(in source: String) -> [String] {
        codeLines(of: source).filter { line in
            line.range(of: #"\bcase\s+\w*[Cc]ancel"#, options: .regularExpression) != nil
        }
    }

    /// The name of each type declared in a source, with the protocols it lists after its colon.
    static func declarations(in source: String) -> [(name: String, conformances: Set<String>)] {
        let code = codeLines(of: source).joined(separator: "\n")
        let regex = try! NSRegularExpression(pattern: #"\b(?:struct|enum|class|actor)\s+(\w+)(?:<[^>{]*>)?\s*:\s*([^{]*)\{"#)
        let range = NSRange(code.startIndex..., in: code)

        return regex.matches(in: code, range: range).compactMap { match in
            guard let name = Range(match.range(at: 1), in: code), let list = Range(match.range(at: 2), in: code) else {
                return nil
            }

            let conformances = code[list]
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

            return (String(code[name]), Set(conformances))
        }
    }

    /// Types that break the rule that a response model is only ever received and an input is only ever sent.
    ///
    /// A `Projection`, or any type in a `Models` folder, is decoded from a response, so it must not be `Encodable`. A
    /// type in a `Parameters` folder is built by the caller and written into a request, so it must not be `Decodable`.
    /// Types that go both ways, such as an identifier or a status, live outside those folders.
    static func directionViolations(in source: String, folder: String) -> [String] {
        let encodable: Set<String> = ["Encodable", "Codable"]
        let decodable: Set<String> = ["Decodable", "Codable"]

        return declarations(in: source).compactMap { name, conformances in
            if (conformances.contains("Projection") || folder == "Models"), !conformances.isDisjoint(with: encodable) {
                return "\(name) is a response model and must not be encodable"
            }

            if folder == "Parameters", !conformances.isDisjoint(with: decodable) {
                return "\(name) is an input and must not be decodable"
            }

            return nil
        }
    }

    static func publicDeclarations(in source: String) -> [String] {
        codeLines(of: source).filter { line in
            line.range(of: #"\b(public|open)\b"#, options: .regularExpression) != nil
        }
    }

    /// Each `.package(` call in a manifest, as written.
    static func packageDependencies(in manifest: String) -> [String] {
        let regex = try! NSRegularExpression(pattern: #"\.package\([^)]*\)"#)
        let range = NSRange(manifest.startIndex..., in: manifest)

        return regex.matches(in: manifest, range: range).compactMap { match in
            Range(match.range, in: manifest).map { String(manifest[$0]) }
        }
    }

    static func disallowedDependencies(in manifest: String) -> [String] {
        packageDependencies(in: manifest).filter { !$0.contains(allowedDependency) }
    }
}
