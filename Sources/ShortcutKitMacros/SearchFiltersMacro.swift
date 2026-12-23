import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@SearchFilters(.owner, .progress([.started]), flags: .archived)` writes the stored term, the initializer, a
/// function for each operator, a `Criterion` enum, a `Field` enum and the terms the filter accepts. The value type of
/// each function comes from `SearchOperators.<Name>`, so the compiler checks that the operator exists.
public struct SearchFiltersMacro: MemberMacro, ExtensionMacro {
    /// What the macro's arguments name.
    private struct Arguments {
        var operators: [Operator] = []
        var flags: [String] = []
        var parameters: [String] = []
    }

    /// One operator named in the macro's arguments.
    private struct Operator {
        let name: String

        /// The values named for `progress` and `has`, or the source named for `state`.
        let values: [String]

        var type: String {
            switch name {
            case "id": "EntityID"
            case "state": values.first == "epicStates" ? "EpicState" : "WorkflowState"
            default: name.prefix(1).uppercased() + name.dropFirst()
            }
        }

        var isChoice: Bool { name == "progress" || name == "has" }

        /// The type of the value a criterion of this operator carries.
        var payload: String {
            switch name {
            case "id": "ID"
            case "progress", "has": type
            default: "SearchOperators.\(type).Value"
            }
        }

        /// What a consumer needs to gather the value, as a `Field.Input`.
        func input() throws -> String {
            switch name {
            case "id": return ".identifier"
            case "estimate": return ".number"
            case "pullRequest": return ".pullRequest"
            case "commit": return ".commit"
            case "branch": return ".branch"
            case "externalLink": return ".address"
            case "title", "description", "comment", "iteration", "externalID", "skillSet", "productArea",
                "technicalArea", "priority", "severity":
                return ".text"
            case "owner", "requester": return ".lookup(.members)"
            case "team": return ".lookup(.teams)"
            case "label": return ".lookup(.labels)"
            case "objective": return ".lookup(.objectives)"
            case "epic": return ".lookup(.epics)"
            case "workflow": return ".lookup(.workflows)"
            case "state": return ".lookup(.\(values.first ?? "workflowStates"))"
            case "created", "updated", "completed", "moved", "started": return ".days"
            case "due": return ".dueDays"
            case "storyType":
                return ".choices(SearchOperators.StoryType.Value.allCases.map { Criterion.storyType($0) })"
            case "progress", "has":
                return ".choices(\(type).allCases.map { Criterion.\(name)($0) })"
            default: throw MacroError("`\(name)` is not an operator a search filter can list.")
            }
        }
    }

    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let arguments = try arguments(of: node)
        let (operators, flags, parameters) = (arguments.operators, arguments.flags, arguments.parameters)
        let allFlags = flags + parameters

        var members: [DeclSyntax] = [
            "public let term: SearchTerm",
            "public init(_ term: SearchTerm) { self.term = term }",
        ]

        members += operators.map(function)
        members += try operators.filter(\.isChoice).map(choices)
        members += flags.map(flag)
        members += parameters.map(parameter)
        members.append(criterion(operators: operators, flags: allFlags))
        members.append(initializer(operators: operators, flags: allFlags))
        members.append(try field(operators: operators, flags: allFlags))
        members.append(
            """
            /// The fields this filter has, each a way to narrow the search.
            public static var fields: [Field] { Field.allCases }
            """)
        members.append(accepted(operators: operators, flags: flags))

        return members
    }

    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard !protocols.isEmpty else {
            return []
        }

        return [try ExtensionDeclSyntax("extension \(type.trimmed): SearchFiltering {}")]
    }
}

extension SearchFiltersMacro {
    private static func capitalized(_ name: String) -> String {
        name.prefix(1).uppercased() + name.dropFirst()
    }

    /// The static function that makes a filter of an operator.
    private static func function(_ filterOperator: Operator) -> DeclSyntax {
        switch filterOperator.name {
        case "id":
            return """
                /// The `id` operator. See ``SearchOperators/EntityID``.
                public static func id(_ value: ID) throws -> Self {
                    Self(try SearchOperators.EntityID.term(for: value.rawValue))
                }
                """

        case "progress", "has":
            return """
                /// The `\(raw: filterOperator.name)` operator, with the values this search accepts. See
                /// ``SearchOperators/\(raw: filterOperator.type)``.
                public static func \(raw: filterOperator.name)(_ value: \(raw: filterOperator.type)) throws -> Self {
                    Self(try SearchOperators.\(raw: filterOperator.type).term(for: value.shared))
                }
                """

        default:
            let (name, type) = (filterOperator.name, filterOperator.type)

            return """
                /// The `\(raw: name)` operator. See ``SearchOperators/\(raw: type)``.
                public static func \(raw: name)(_ value: SearchOperators.\(raw: type).Value) throws -> Self {
                    Self(try SearchOperators.\(raw: type).term(for: value))
                }
                """
        }
    }

    /// The nested enum of the values a search accepts for `progress` or `has`.
    private static func choices(_ filterOperator: Operator) throws -> DeclSyntax {
        guard !filterOperator.values.isEmpty else {
            let name = filterOperator.name
            throw MacroError("Name the values `\(name)` accepts, such as `.\(name)([.owner])`.")
        }

        let cases = filterOperator.values.map { "case \($0)" }.joined(separator: "\n")
        let shared = filterOperator.values.map { "case .\($0): .\($0)" }.joined(separator: "\n")

        return """
            /// The values of `\(raw: filterOperator.name)` this search accepts.
            public enum \(raw: filterOperator.type): Sendable, Hashable, CaseIterable {
                \(raw: cases)

                package var shared: SearchOperators.\(raw: filterOperator.type) {
                    switch self {
                    \(raw: shared)
                    }
                }
            }
            """
    }

    /// A flag the API takes as a parameter of the request, written from ``SearchTerm/Parameter``.
    private static func parameter(_ name: String) -> DeclSyntax {
        """
        /// The `\(raw: name)` flag, sent as a parameter of the request.
        public static var \(raw: name): Self {
            Self(SearchTerm(.\(raw: name)))
        }
        """
    }

    private static func flag(_ name: String) -> DeclSyntax {
        let type = capitalized(name)

        return """
            /// The `\(raw: name)` flag. See ``SearchFlags/\(raw: type)``.
            public static var \(raw: name): Self {
                Self(SearchFlags.\(raw: type).term)
            }
            """
    }

    /// One way of narrowing the search, with the value it carries.
    private static func criterion(operators: [Operator], flags: [String]) -> DeclSyntax {
        let cases =
            operators.map { "case \($0.name)(\($0.payload))" }
            + flags.map { "case \($0)" }
        let fields =
            operators.map { "case .\($0.name): .\($0.name)" }
            + flags.map { "case .\($0): .\($0)" }

        return """
            /// One way of narrowing this search, with its value. Make a filter from one with `init(_:)`.
            public enum Criterion: Sendable, Equatable {
                \(raw: cases.joined(separator: "\n"))

                /// The field this criterion narrows by.
                public var field: Field {
                    switch self {
                    \(raw: fields.joined(separator: "\n"))
                    }
                }
            }
            """
    }

    private static func initializer(operators: [Operator], flags: [String]) -> DeclSyntax {
        let cases =
            operators.map { "case .\($0.name)(let value): self = try .\($0.name)(value)" }
            + flags.map { "case .\($0): self = .\($0)" }

        return """
            /// The filter for a criterion.
            public init(_ criterion: Criterion) throws {
                switch criterion {
                \(raw: cases.joined(separator: "\n"))
                }
            }
            """
    }

    /// What this search can narrow by, and what each needs to be given.
    private static func field(operators: [Operator], flags: [String]) throws -> DeclSyntax {
        let names = (operators.map(\.name) + flags).map { "case \($0)" }.joined(separator: "\n")
        let inputs =
            try operators.map { "case .\($0.name): \(try $0.input())" }
            + flags.map { "case .\($0): .flag" }

        return """
            /// What this search can narrow by.
            public enum Field: Sendable, Hashable, CaseIterable {
                \(raw: names)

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
                    \(raw: inputs.joined(separator: "\n"))
                    }
                }
            }
            """
    }

    /// The names and terms a `.raw` filter is checked against.
    private static func accepted(operators: [Operator], flags: [String]) -> DeclSyntax {
        let names = operators.filter { !$0.isChoice }.map { "SearchOperators.\($0.type).operatorName" }
        let flagTerms = flags.map { "SearchFlags.\(capitalized($0)).term.text" }
        let choiceTerms = operators.filter(\.isChoice).map {
            "\($0.type).allCases.compactMap { try? SearchOperators.\($0.type).term(for: $0.shared).text }"
        }

        var parts = choiceTerms

        if !flagTerms.isEmpty {
            parts.insert("[\(flagTerms.joined(separator: ", "))]", at: 0)
        }

        return """
            public static let accepted = SearchAcceptance(
                names: [\(raw: names.joined(separator: ", "))],
                terms: \(raw: parts.isEmpty ? "[]" : parts.joined(separator: " + ")))
            """
    }

    /// The operators, the flags and the parameters from
    /// `@SearchFilters(.owner, .progress([.started]), flags: .overdue, parameters: .archived)`.
    private static func arguments(
        of node: AttributeSyntax
    ) throws -> Arguments {
        guard let arguments = node.arguments?.as(LabeledExprListSyntax.self) else {
            return Arguments()
        }

        enum Section {
            case operators
            case flags
            case parameters
        }

        var operators: [Operator] = []
        var flags: [String] = []
        var parameters: [String] = []
        var section = Section.operators

        for argument in arguments {
            switch argument.label?.text {
            case "flags": section = .flags
            case "parameters": section = .parameters
            default: break
            }

            if let member = argument.expression.as(MemberAccessExprSyntax.self), member.base == nil {
                let name = member.declName.baseName.text

                switch section {
                case .operators: operators.append(Operator(name: name, values: []))
                case .flags: flags.append(name)
                case .parameters: parameters.append(name)
                }

                continue
            }

            guard section == .operators,
                let call = argument.expression.as(FunctionCallExprSyntax.self),
                let member = call.calledExpression.as(MemberAccessExprSyntax.self), member.base == nil
            else {
                throw MacroError("Name each operator with a leading dot, such as `@SearchFilters(.owner)`.")
            }

            operators.append(Operator(name: member.declName.baseName.text, values: try values(of: call)))
        }

        return Arguments(operators: operators, flags: flags, parameters: parameters)
    }

    /// The names inside `.has([.owner, .team])`, or the one name in `.state(.epicStates)`.
    private static func values(of call: FunctionCallExprSyntax) throws -> [String] {
        guard let first = call.arguments.first?.expression else {
            return []
        }

        if let array = first.as(ArrayExprSyntax.self) {
            return try array.elements.map { element in
                guard let member = element.expression.as(MemberAccessExprSyntax.self), member.base == nil else {
                    throw MacroError("Name each value with a leading dot, such as `.has([.owner])`.")
                }

                return member.declName.baseName.text
            }
        }

        if let member = first.as(MemberAccessExprSyntax.self), member.base == nil {
            return [member.declName.baseName.text]
        }

        throw MacroError("Name each value with a leading dot, such as `.has([.owner])`.")
    }
}
