import SwiftCompilerPlugin
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@Entity(Member.Field.self)` reads the stored properties of a struct and writes what `FieldsModel` needs: the
/// `fields` it asks for, and an `init(from:)` that reads each property with the field descriptor of the same name. The
/// compiler then checks each property's type, and so its nullability, against the descriptor.
public struct EntityMacro: MemberMacro, ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let fieldType = try fieldEnum(of: node)
        let properties = declaration.memberBlock.members.compactMap(property(of:))
        let access = declaration.modifiers.contains { $0.name.tokenKind == .keyword(.public) } ? "public " : ""

        guard properties.contains(where: { $0 == "id" }) else {
            throw MacroError("A model needs an `id` property, because every request asks for it.")
        }

        let others = properties.filter { $0 != "id" }.map { "\(fieldType).\($0)" }.joined(separator: ", ")

        let reads = properties.map { "self.\($0) = try container.decode(\(fieldType).\($0))" }
            .joined(separator: "\n    ")

        return [
            """
            \(raw: access)static var fields: Fields<\(raw: fieldType)> { Fields(\(raw: others)) }
            """,
            """
            \(raw: access)init(from decoder: any Decoder) throws {
                let container = try FieldContainer<\(raw: fieldType)>(decoder)
                \(raw: reads)
            }
            """,
        ]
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

        return [try ExtensionDeclSyntax("extension \(type.trimmed): FieldsModel {}")]
    }

    /// `Member.Field` from `@Entity(Member.Field.self)`.
    private static func fieldEnum(of node: AttributeSyntax) throws -> String {
        guard
            let arguments = node.arguments?.as(LabeledExprListSyntax.self),
            let member = arguments.first?.expression.as(MemberAccessExprSyntax.self),
            member.declName.baseName.text == "self",
            let base = member.base
        else {
            throw MacroError("Pass the resource's field enum, such as `@Entity(Member.Field.self)`.")
        }

        return base.trimmedDescription
    }

    /// The name of a stored property that has a type and no default value.
    private static func property(of member: MemberBlockItemSyntax) -> String? {
        guard
            let variable = member.decl.as(VariableDeclSyntax.self),
            !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) }),
            variable.bindings.count == 1,
            let binding = variable.bindings.first,
            binding.accessorBlock == nil,
            binding.initializer == nil,
            binding.typeAnnotation != nil
        else {
            return nil
        }

        return binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
    }
}

struct MacroError: Error, CustomStringConvertible {
    let description: String

    init(_ description: String) {
        self.description = description
    }
}

@main
struct ShortcutKitMacrosPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        EntityMacro.self, SearchFiltersMacro.self, UpdateFieldsMacro.self, CreateFieldsMacro.self, KeyMacro.self,
    ]
}
