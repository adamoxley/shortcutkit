import SwiftSyntax
import SwiftSyntaxMacros

/// `@Key` is a marker: it writes nothing itself. `@CreateFields`, `@UpdateFields` and `@Entity` read it from the
/// property it is on.
public struct KeyMacro: PeerMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        []
    }
}
