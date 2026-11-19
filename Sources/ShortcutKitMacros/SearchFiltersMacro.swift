import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@SearchFilters(.owner, .progress)` writes the stored term, the initializer, a function for each operator, and the
/// list of operator names. The value type of each function comes from `SearchOperators.<Name>`, so the compiler checks
/// that the operator exists.
public struct SearchFiltersMacro: MemberMacro, ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let names = try operatorNames(of: node)

        let functions = names.map { name -> DeclSyntax in
            let type = name.prefix(1).uppercased() + name.dropFirst()

            return """
                /// The `\(raw: name)` operator. See ``SearchOperators/\(raw: type)``.
                public static func \(raw: name)(_ value: SearchOperators.\(raw: type).Value) -> Self {
                    Self(SearchOperators.\(raw: type).term(for: value))
                }
                """
        }

        let listed = names.map { "\"\($0)\"" }.joined(separator: ", ")

        return [
            "public let term: SearchTerm",
            "public init(_ term: SearchTerm) { self.term = term }",
            """
            /// The operators this filter accepts, besides the ones every filter has.
            public static let operators: [String] = [\(raw: listed)]
            """,
        ] + functions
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

    /// The names from `@SearchFilters(.owner, .progress)`.
    private static func operatorNames(of node: AttributeSyntax) throws -> [String] {
        guard let arguments = node.arguments?.as(LabeledExprListSyntax.self) else {
            return []
        }

        return try arguments.map { argument in
            guard let member = argument.expression.as(MemberAccessExprSyntax.self), member.base == nil else {
                throw MacroError("Name each operator with a leading dot, such as `@SearchFilters(.owner)`.")
            }

            return member.declName.baseName.text
        }
    }
}
