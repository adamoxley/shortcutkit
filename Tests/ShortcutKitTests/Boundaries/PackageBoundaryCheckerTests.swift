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
        let source = "import Foundation\nimport SwiftUI\nimport Alamofire"
        let violations = PackageBoundary.disallowedImports(in: source, allowed: ["Foundation"])

        #expect(violations == ["SwiftUI", "Alamofire"])
    }

    @Test func ignoresImportsAndNamesInComments() {
        let source = "// import UIKit\n// SwiftUI is not used here\nimport Foundation"

        #expect(PackageBoundary.disallowedImports(in: source, allowed: ["Foundation"]).isEmpty)
        #expect(PackageBoundary.forbiddenReferences(in: source).isEmpty)
    }

    @Test func flagsACodeReferenceToAnotherLocalPackage() {
        let source = "let view = SwiftUI.Text.self"

        #expect(PackageBoundary.forbiddenReferences(in: source) == ["SwiftUI"])
    }

    @Test func flagsAStorageAPI() {
        let source = "UserDefaults.standard.set(token, forKey: \"token\")\nlet manager = FileManager.default\n// Keychain"

        #expect(PackageBoundary.storageReferences(in: source) == ["UserDefaults", "FileManager"])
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

    @Test func readsTheTypesADeclarationConformsTo() {
        let source = """
        public struct Summary: Projection, Equatable {}
        public enum Order: Sendable, Hashable {}
        public struct Page<Item: Decodable & Sendable>: Decodable, Sendable {}
        // struct Hidden: Codable {}
        """

        let declarations = PackageBoundary.declarations(in: source)

        #expect(declarations.map(\.name) == ["Summary", "Order", "Page"])
        #expect(declarations[0].conformances == ["Projection", "Equatable"])
        #expect(declarations[2].conformances == ["Decodable", "Sendable"])
    }

    @Test func flagsAnEncodableResponseModelAndADecodableInput() {
        let encodableProjection = "struct Summary: Projection, Encodable {}"
        let encodableModel = "struct Reference: Codable, Sendable {}"
        let decodableInput = "struct Update: Sendable, Decodable {}"

        #expect(PackageBoundary.directionViolations(in: encodableProjection, folder: "Epics").count == 1)
        #expect(PackageBoundary.directionViolations(in: encodableModel, folder: "Models").count == 1)
        #expect(PackageBoundary.directionViolations(in: decodableInput, folder: "Parameters").count == 1)
    }

    @Test func acceptsAResponseModelThatIsOnlyDecodableAndAnInputThatIsNeither() {
        let model = "struct Reference: Decodable, Sendable, Hashable {}"
        let projection = "struct Summary: Projection, Equatable {}"
        let input = "struct Update: Sendable {}"
        let order = "enum Order: Sendable, Hashable {}"

        #expect(PackageBoundary.directionViolations(in: model, folder: "Models").isEmpty)
        #expect(PackageBoundary.directionViolations(in: projection, folder: "Models").isEmpty)
        #expect(PackageBoundary.directionViolations(in: input, folder: "Parameters").isEmpty)
        #expect(PackageBoundary.directionViolations(in: order, folder: "Parameters").isEmpty)
    }

    @Test func aTypeThatGoesBothWaysIsFineOutsideTheModelAndParameterFolders() {
        let identifier = "struct Identifier<Resource, RawValue: Hashable & Codable>: Hashable, Codable {}"

        #expect(PackageBoundary.directionViolations(in: identifier, folder: "Identifiers").isEmpty)
    }

    @Test func flagsAnExtraOrLocalDependency() {
        let manifest = """
        dependencies: [
            .package(url: "https://github.com/apple/swift-http-types", from: "1.0.0"),
            .package(url: "https://github.com/example/other", from: "1.0.0"),
            .package(path: "../OtherPackage"),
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
