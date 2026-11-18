import SwiftCompilerPlugin
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@Entity(Member.Field.self)` reads the stored properties of a struct and writes what `FieldsModel` needs: the
/// `fields` it asks for, and an `init(from:)` that reads each one with the field enum as its keys.
public struct EntityMacro: MemberMacro, ExtensionMacro {
    private struct Property {
        let name: String
        let type: TypeSyntax
        let isOptional: Bool
        let decodedType: TypeSyntax
    }

    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let fieldType = try fieldEnum(of: node)
        let properties = declaration.memberBlock.members.compactMap(property(of:))
        let access = declaration.modifiers.contains { $0.name.tokenKind == .keyword(.public) } ? "public " : ""

        guard properties.contains(where: { $0.name == "id" }) else {
            throw MacroError("A model needs an `id` property, because every request asks for it.")
        }

        let others = properties.filter { $0.name != "id" }.map { ".\($0.name)" }.joined(separator: ", ")

        let reads = properties.map { property -> String in
            let call = property.isOptional ? "decodeIfPresent" : "decode"
            let type = property.decodedType.trimmedDescription

            return "self.\(property.name) = try container.\(call)(\(type).self, forKey: .\(property.name))"
        }.joined(separator: "\n    ")

        return [
            """
            \(raw: access)static var fields: Fields<\(raw: fieldType)> { [\(raw: others)] }
            """,
            """
            \(raw: access)init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: \(raw: fieldType).self)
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

    private static func property(of member: MemberBlockItemSyntax) -> Property? {
        guard
            let variable = member.decl.as(VariableDeclSyntax.self),
            !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) }),
            variable.bindings.count == 1,
            let binding = variable.bindings.first,
            binding.accessorBlock == nil,
            binding.initializer == nil,
            let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text,
            let type = binding.typeAnnotation?.type
        else {
            return nil
        }

        if let optional = type.as(OptionalTypeSyntax.self) {
            return Property(name: name, type: type, isOptional: true, decodedType: optional.wrappedType)
        }

        return Property(name: name, type: type, isOptional: false, decodedType: type)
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
    let providingMacros: [any Macro.Type] = [EntityMacro.self]
}
