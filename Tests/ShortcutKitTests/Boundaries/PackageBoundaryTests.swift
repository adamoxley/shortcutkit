import Foundation
import Testing
import ShortcutKit

/// The rules for the real package. A failure names the file and what broke the rule.
@Suite struct PackageBoundaryTests {
    @Test func importsOnlyWhatTheTargetMayUse() throws {
        let allowed = try #require(PackageBoundary.allowedImports["ShortcutKit"])
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: "ShortcutKit") {
            let source = try String(contentsOf: file, encoding: .utf8)

            for module in PackageBoundary.disallowedImports(in: source, allowed: allowed) {
                violations.append("\(file.lastPathComponent) imports \(module)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    @Test func neverNamesAUIFramework() throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: "ShortcutKit") {
            let source = try String(contentsOf: file, encoding: .utf8)

            for name in PackageBoundary.forbiddenReferences(in: source) {
                violations.append("\(file.lastPathComponent) mentions \(name)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    @Test func neverPersistsAnything() throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: "ShortcutKit") {
            let source = try String(contentsOf: file, encoding: .utf8)

            for name in PackageBoundary.storageReferences(in: source) {
                violations.append("\(file.lastPathComponent) uses \(name)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    @Test func aResponseModelIsNeverEncodableAndAnInputIsNeverDecodable() throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: "ShortcutKit") {
            let source = try String(contentsOf: file, encoding: .utf8)
            let folder = file.deletingLastPathComponent().lastPathComponent

            for violation in PackageBoundary.directionViolations(in: source, folder: folder) {
                violations.append("\(file.lastPathComponent): \(violation)")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }

    /// The source check above catches a declaration, and this catches what a type gets some other way.
    @Test func theTypesWeHaveCannotBeSentOrReadTheWrongWay() {
        let responseModels: [Any.Type] = [
            Epic.Summary.self, Epic.Detail.self, Epic.Health.Update.self, Epic.State.Summary.self,
            Epic.Workflow.Summary.self, Member.Summary.self
        ]

        for type in responseModels {
            #expect(!(type is any Encodable.Type), "\(type) can be encoded")
        }

        #expect(!(Epic.Update.self is any Decodable.Type))
        #expect(!(Epic.Update.self is any Encodable.Type))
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

    @Test func theHTTPLayerExposesNoPublicSymbol() throws {
        var violations: [String] = []

        for file in try PackageBoundary.sourceFiles(ofTarget: "ShortcutKit/Transport") {
            let source = try String(contentsOf: file, encoding: .utf8)

            for line in PackageBoundary.publicDeclarations(in: source) {
                violations.append("\(file.lastPathComponent): \(line.trimmingCharacters(in: .whitespaces))")
            }
        }

        #expect(violations.isEmpty, "\(violations)")
    }
}
