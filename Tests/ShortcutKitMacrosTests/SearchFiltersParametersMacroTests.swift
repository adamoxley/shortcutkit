import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing

@testable import ShortcutKitMacros

@Suite struct SearchFiltersParametersMacroTests {
    private let macros: [String: any Macro.Type] = ["SearchFilters": SearchFiltersMacro.self]

    @Test("`parameters:` writes a static filter, a criterion and an on/off field for each parameter")
    // swiftlint:disable:next function_body_length
    func parameters() {
        assertMacroExpansion(
            """
            @SearchFilters(parameters: .archived)
            struct SearchFilter: Sendable, Hashable {}
            """,
            expandedSource: """

                struct SearchFilter: Sendable, Hashable {

                    public let term: SearchTerm

                    public init(_ term: SearchTerm) {
                        self.term = term
                    }

                    /// The `archived` flag, sent as a parameter of the request.
                    public static var archived: Self {
                        Self(SearchTerm(.archived))
                    }

                    /// One way of narrowing this search, with its value. Make a filter from one with `init(_:)`.
                    public enum Criterion: Sendable, Equatable {
                        case archived

                        /// The field this criterion narrows by.
                        public var field: Field {
                            switch self {
                            case .archived:
                                .archived
                            }
                        }
                    }

                    /// The filter for a criterion.
                    public init(_ criterion: Criterion) throws {
                        switch criterion {
                        case .archived:
                            self = .archived
                        }
                    }

                    /// What this search can narrow by.
                    public enum Field: Sendable, Hashable, CaseIterable {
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
                        names: [],
                        terms: [])
                }
                """,
            macros: macros
        )
    }
}
