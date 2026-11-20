import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing

@testable import ShortcutKitMacros

@Suite struct SearchFiltersMacroTests {
    private let macros: [String: any Macro.Type] = ["SearchFilters": SearchFiltersMacro.self]

    @Test func itWritesAFunctionForEachOperatorFromTheCatalogOfTheSameName() {
        assertMacroExpansion(
            """
            @SearchFilters(.owner, .progress)
            struct SearchFilter: Sendable, Hashable {}
            """,
            expandedSource: """
                struct SearchFilter: Sendable, Hashable {

                    public let term: SearchTerm

                    public init(_ term: SearchTerm) {
                        self.term = term
                    }

                    /// The operators this filter accepts, besides the ones every filter has.
                    public static let operators: [String] = ["owner", "progress"]

                    /// The `owner` operator. See ``SearchOperators/Owner``.
                    public static func owner(_ value: SearchOperators.Owner.Value) -> Self {
                        Self(SearchOperators.Owner.term(for: value))
                    }

                    /// The `progress` operator. See ``SearchOperators/Progress``.
                    public static func progress(_ value: SearchOperators.Progress.Value) -> Self {
                        Self(SearchOperators.Progress.term(for: value))
                    }
                }
                """,
            macros: macros
        )
    }

    @Test func itWritesAStaticPropertyForEachFlagAndTypesTheIdWithTheResourcesOwnIdentifier() {
        assertMacroExpansion(
            """
            @SearchFilters(.id, flags: .archived, .blocked)
            struct SearchFilter: Sendable, Hashable {}
            """,
            expandedSource: """
                struct SearchFilter: Sendable, Hashable {

                    public let term: SearchTerm

                    public init(_ term: SearchTerm) {
                        self.term = term
                    }

                    /// The operators this filter accepts, besides the ones every filter has.
                    public static let operators: [String] = ["id", "archived", "blocked"]

                    /// The `id` operator. See ``SearchOperators/EntityID``.
                    public static func id(_ value: ID) -> Self {
                        Self(SearchOperators.EntityID.term(for: value.rawValue))
                    }

                    /// The `archived` flag. See ``SearchFlags/Archived``.
                    public static var archived: Self {
                        Self(SearchFlags.Archived.term)
                    }

                    /// The `blocked` flag. See ``SearchFlags/Blocked``.
                    public static var blocked: Self {
                        Self(SearchFlags.Blocked.term)
                    }
                }
                """,
            macros: macros
        )
    }

    @Test func anOperatorNamedWithoutALeadingDotIsRejected() {
        assertMacroExpansion(
            """
            @SearchFilters(SearchOperatorName.owner)
            struct SearchFilter: Sendable, Hashable {}
            """,
            expandedSource: """
                struct SearchFilter: Sendable, Hashable {}
                """,
            diagnostics: [
                .init(message: "Name each operator with a leading dot, such as `@SearchFilters(.owner)`.", line: 1, column: 1)
            ],
            macros: macros
        )
    }
}
