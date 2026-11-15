import Foundation
import Testing

/// The rules for the real package. A failure names the file and what broke the rule.
@Suite struct PackageBoundaryTests {
    @Test(arguments: ["ShortcutKit", "Transport", "ShortcutKitTesting"])
    func importsOnlyWhatTheTargetMayUse(target: String) throws {
        let allowed = try #require(PackageBoundary.allowedImports[target])
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: target) {
            let source = try String(contentsOf: file, encoding: .utf8)

            for module in PackageBoundary.disallowedImports(in: source, allowed: allowed) {
                violations.append("\(file.lastPathComponent) imports \(module)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    @Test(arguments: ["ShortcutKit", "Transport", "ShortcutKitTesting"])
    func neverNamesTheAppUIFrameworksOrOtherLocalPackages(target: String) throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: target) {
            let source = try String(contentsOf: file, encoding: .utf8)

            for name in PackageBoundary.forbiddenReferences(in: source) {
                violations.append("\(file.lastPathComponent) mentions \(name)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    @Test(arguments: ["ShortcutKit", "Transport"])
    func neverPersistsAnything(target: String) throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: target) {
            let source = try String(contentsOf: file, encoding: .utf8)

            for name in PackageBoundary.storageReferences(in: source) {
                violations.append("\(file.lastPathComponent) uses \(name)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    @Test func theSDKDoesNotDependOnItsTestingProduct() throws {
        let manifest = try PackageBoundary.manifest()
        let declaration = try #require(PackageBoundary.targetDeclaration(named: "ShortcutKit", in: manifest))

        #expect(!declaration.contains("ShortcutKitTesting"), "\(declaration)")
    }

    @Test func shortcutErrorHasNoCancellationCase() throws {
        let file = PackageBoundary.packageRoot.appending(path: "Sources/ShortcutKit/ShortcutError.swift")
        let source = try String(contentsOf: file, encoding: .utf8)

        #expect(PackageBoundary.cancellationCases(in: source).isEmpty)
    }

    @Test func offersNoRetryOption() throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: "ShortcutKit") {
            let source = try String(contentsOf: file, encoding: .utf8)

            for name in PackageBoundary.retryOptions(in: source) {
                violations.append("\(file.lastPathComponent) has \(name)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    @Test func declaresOnlySwiftHTTPTypesAsAnExternalDependency() throws {
        let manifest = try PackageBoundary.manifest()

        #expect(PackageBoundary.packageDependencies(in: manifest).count == 1)
        #expect(PackageBoundary.disallowedDependencies(in: manifest).isEmpty)
    }

    @Test func transportExposesNoPublicSymbol() throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: "Transport") {
            let source = try String(contentsOf: file, encoding: .utf8)

            for line in PackageBoundary.publicDeclarations(in: source) {
                violations.append("\(file.lastPathComponent): \(line.trimmingCharacters(in: .whitespaces))")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }
}
