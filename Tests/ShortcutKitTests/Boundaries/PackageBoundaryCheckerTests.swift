import Testing

/// The checks must fail when a rule is broken, so each is tried on source that breaks it.
@Suite struct PackageBoundaryCheckerTests {
    @Test func findsEveryKindOfImport() {
        let source = """
        import Foundation
        @preconcurrency import HTTPTypes
        import struct Foundation.URL
        public import SwiftUI
        @_exported import UIKit
        """

        #expect(PackageBoundary.importedModules(in: source) == ["Foundation", "HTTPTypes", "Foundation", "SwiftUI", "UIKit"])
    }

    @Test func flagsAnImportOutsideTheAllowedSet() {
        let source = "import Foundation\nimport SwiftUI\nimport NetworkKit"
        let violations = PackageBoundary.disallowedImports(in: source, allowed: ["Foundation"])

        #expect(violations == ["SwiftUI", "NetworkKit"])
    }

    @Test func ignoresImportsAndNamesInComments() {
        let source = "// import UIKit\n// copied from NetworkKit\nimport Foundation"

        #expect(PackageBoundary.disallowedImports(in: source, allowed: ["Foundation"]).isEmpty)
        #expect(PackageBoundary.forbiddenReferences(in: source).isEmpty)
    }

    @Test func flagsACodeReferenceToAnotherLocalPackage() {
        let source = "let client = NetworkKit.HTTPClient.self"

        #expect(PackageBoundary.forbiddenReferences(in: source) == ["NetworkKit"])
    }

    @Test func flagsAStorageAPI() {
        let source = "UserDefaults.standard.set(token, forKey: \"token\")\nlet manager = FileManager.default\n// Keychain"

        #expect(PackageBoundary.storageReferences(in: source) == ["UserDefaults", "FileManager"])
    }

    @Test func readsATargetDeclarationAndFlagsADependencyOnTesting() {
        let manifest = """
        .target(
            name: "ShortcutKit",
            dependencies: ["Transport", "ShortcutKitTesting"]
        ),
        .target(
            name: "ShortcutKitTesting",
            dependencies: ["ShortcutKit"]
        ),
        """
        let sdk = PackageBoundary.targetDeclaration(named: "ShortcutKit", in: manifest)
        let testing = PackageBoundary.targetDeclaration(named: "ShortcutKitTesting", in: manifest)

        #expect(sdk?.contains("ShortcutKitTesting") == true)
        #expect(testing?.contains("dependencies: [\"ShortcutKit\"]") == true)
        #expect(PackageBoundary.targetDeclaration(named: "Missing", in: manifest) == nil)
    }

    @Test func flagsACancellationCase() {
        let source = "enum E {\n    case transport\n    case cancelled\n    case requestCancelled(String)\n    // case cancelled\n}"

        #expect(PackageBoundary.cancellationCases(in: source).count == 2)
    }

    @Test func flagsARetryOption() {
        let source = "public var maxRetries = 3\nlet retryPolicy = Policy()\n// retries are the caller's choice"

        #expect(PackageBoundary.retryOptions(in: source) == ["maxRetries", "retryPolicy"])
    }

    @Test func flagsAPublicOrOpenDeclaration() {
        let source = """
        public struct A {}
        open class B {}
        package struct C {}
        struct D {}
        // public struct E {}
        """

        #expect(PackageBoundary.publicDeclarations(in: source).count == 2)
    }

    @Test func flagsAnExtraOrLocalDependency() {
        let manifest = """
        dependencies: [
            .package(url: "https://github.com/apple/swift-http-types", from: "1.0.0"),
            .package(url: "https://github.com/example/other", from: "1.0.0"),
            .package(path: "../NetworkKit"),
        ],
        """

        #expect(PackageBoundary.packageDependencies(in: manifest).count == 3)
        #expect(PackageBoundary.disallowedDependencies(in: manifest).count == 2)
    }

    @Test func acceptsTheAllowedDependencyAlone() {
        let manifest = #".package(url: "https://github.com/apple/swift-http-types", from: "1.0.0")"#

        #expect(PackageBoundary.disallowedDependencies(in: manifest).isEmpty)
    }
}
