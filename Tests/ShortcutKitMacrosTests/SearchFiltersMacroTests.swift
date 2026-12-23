import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing

@testable import ShortcutKitMacros

@Suite struct SearchFiltersMacroTests {
    private let macros: [String: any Macro.Type] = ["SearchFilters": SearchFiltersMacro.self]

    // swiftlint:disable:next function_body_length
    @Test func itWritesTheFiltersCriteriaFieldsAndAcceptedTerms() {
        assertMacroExpansion(
            """
            @SearchFilters(.id, .owner, .progress([.started]), .state(.epicStates), flags: .archived)
            struct SearchFilter: Sendable, Hashable {}
            """,
            expandedSource: """
                struct SearchFilter: Sendable, Hashable {

                    public let term: SearchTerm

                    public init(_ term: SearchTerm) {
                        self.term = term
                    }

                    /// The `id` operator. See ``SearchOperators/EntityID``.
                    public static func id(_ value: ID) throws -> Self {
                        Self(try SearchOperators.EntityID.term(for: value.rawValue))
                    }

                    /// The `owner` operator. See ``SearchOperators/Owner``.
                    public static func owner(_ value: SearchOperators.Owner.Value) throws -> Self {
                        Self(try SearchOperators.Owner.term(for: value))
                    }

                    /// The `progress` operator, with the values this search accepts. See
                    /// ``SearchOperators/Progress``.
                    public static func progress(_ value: Progress) throws -> Self {
                        Self(try SearchOperators.Progress.term(for: value.shared))
                    }

                    /// The `state` operator. See ``SearchOperators/EpicState``.
                    public static func state(_ value: SearchOperators.EpicState.Value) throws -> Self {
                        Self(try SearchOperators.EpicState.term(for: value))
                    }

                    /// The values of `progress` this search accepts.
                    public enum Progress: Sendable, Hashable, CaseIterable {
                        case started

                        package var shared: SearchOperators.Progress {
                            switch self {
                            case .started:
                                .started
                            }
                        }
                    }

                    /// The `archived` flag. See ``SearchFlags/Archived``.
                    public static var archived: Self {
                        Self(SearchFlags.Archived.term)
                    }

                    /// One way of narrowing this search, with its value. Make a filter from one with `init(_:)`.
                    public enum Criterion: Sendable, Equatable {
                        case id(ID)
                        case owner(SearchOperators.Owner.Value)
                        case progress(Progress)
                        case state(SearchOperators.EpicState.Value)
                        case archived

                        /// The field this criterion narrows by.
                        public var field: Field {
                            switch self {
                            case .id:
                                .id
                            case .owner:
                                .owner
                            case .progress:
                                .progress
                            case .state:
                                .state
                            case .archived:
                                .archived
                            }
                        }
                    }

                    /// The filter for a criterion.
                    public init(_ criterion: Criterion) throws {
                        switch criterion {
                        case .id(let value):
                            self = try .id(value)
                        case .owner(let value):
                            self = try .owner(value)
                        case .progress(let value):
                            self = try .progress(value)
                        case .state(let value):
                            self = try .state(value)
                        case .archived:
                            self = .archived
                        }
                    }

                    /// What this search can narrow by.
                    public enum Field: Sendable, Hashable, CaseIterable {
                        case id
                        case owner
                        case progress
                        case state
                        case archived

                        /// What a field needs to be given.
                        public enum Input: Sendable, Equatable {
                            /// The identifier of what is searched, such as a story's.
                            case identifier
                            /// A whole number, such as points.
                            case number
                            /// Words, as ``SearchText``.
                            case text
                            /// A web address.
                            case address
                            /// A pull request, as ``SearchPullRequest``.
                            case pullRequest
                            /// A commit, as ``SearchCommit``.
                            case commit
                            /// A branch, as ``Branch/Full``.
                            case branch
                            /// Nothing: the field is on or off.
                            case flag
                            /// A day or a range of days, as ``SearchDays``.
                            case days
                            /// A day or a range of days that can end at tomorrow, as ``SearchDueDays``.
                            case dueDays
                            /// One of these criteria, each of which is complete.
                            case choices([Criterion])
                            /// Something the workspace holds, listed by the source.
                            case lookup(LookupSource)
                        }

                        /// What this field needs to be given.
                        public var input: Input {
                            switch self {
                            case .id:
                                .identifier
                            case .owner:
                                .lookup(.members)
                            case .progress:
                                .choices(Progress.allCases.map {
                                        Criterion.progress($0)
                                    })
                            case .state:
                                .lookup(.epicStates)
                            case .archived:
                                .flag
                            }
                        }
                    }

                    /// The fields this filter has, each a way to narrow the search.
                    public static var fields: [Field] {
                        Field.allCases
                    }

                    public static let accepted = SearchAcceptance(
                        names: [SearchOperators.EntityID.operatorName, SearchOperators.Owner.operatorName, SearchOperators.EpicState.operatorName],
                        terms: [SearchFlags.Archived.term.text] + Progress.allCases.compactMap {
                            try? SearchOperators.Progress.term(for: $0.shared).text
                        })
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

    @Test func aChoiceOperatorWithNoValuesIsRejected() {
        assertMacroExpansion(
            """
            @SearchFilters(.has([]))
            struct SearchFilter: Sendable, Hashable {}
            """,
            expandedSource: """
                struct SearchFilter: Sendable, Hashable {}
                """,
            diagnostics: [
                .init(message: "Name the values `has` accepts, such as `.has([.owner])`.", line: 1, column: 1)
            ],
            macros: macros
        )
    }
}
