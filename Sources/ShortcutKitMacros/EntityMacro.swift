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
        let properties = try declaration.memberBlock.members.compactMap(property(of:))
        let access = declaration.modifiers.contains { $0.name.tokenKind == .keyword(.public) } ? "public " : ""

        guard let identifier = properties.first(where: { $0.name == "id" }) else {
            throw MacroError("A model needs an `id` property, because every request asks for it.")
        }

        guard identifier.field == nil else {
            throw MacroError("`id` is always read from the field `id`, so it cannot have a `@Key`.")
        }

        // Each property reads the field it names with `@Key`, or else the field of its own name.
        func field(_ property: EntityProperty) -> String {
            property.field ?? "\(fieldType).\(property.name)"
        }

        var requested: [String] = []
        for property in properties where property.name != "id" && !requested.contains(field(property)) {
            requested.append(field(property))
        }

        let requestedList = requested.joined(separator: ", ")

        let reads = properties.map { "self.\($0.name) = try container.decode(\(field($0)))" }
            .joined(separator: "\n    ")

        return [
            """
            \(raw: access)static var fields: Fields<\(raw: fieldType)> { Fields(\(raw: requestedList)) }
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

    /// A stored property that has a type and no default value, and the field its `@Key` names, if it has one.
    private static func property(of member: MemberBlockItemSyntax) throws -> EntityProperty? {
        guard
            let variable = member.decl.as(VariableDeclSyntax.self),
            !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) }),
            variable.bindings.count == 1,
            let binding = variable.bindings.first,
            binding.accessorBlock == nil,
            binding.initializer == nil,
            binding.typeAnnotation != nil,
            let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
        else {
            return nil
        }

        return EntityProperty(name: name, field: try keyedField(of: variable))
    }

    /// The field in `@Key(Member.Field.mentionName)`, as written, or `nil` when the property has no `@Key`.
    private static func keyedField(of variable: VariableDeclSyntax) throws -> String? {
        for attribute in variable.attributes {
            guard
                case .attribute(let attribute) = attribute,
                attribute.attributeName.trimmedDescription == "Key",
                let argument = attribute.arguments?.as(LabeledExprListSyntax.self)?.first?.expression
            else {
                continue
            }

            guard !argument.is(StringLiteralExprSyntax.self) else {
                throw MacroError(
                    "A model's `@Key` names a field, such as `@Key(Member.Field.mentionName)`, not a string.")
            }

            return argument.trimmedDescription
        }

        return nil
    }
}

private struct EntityProperty {
    let name: String
    let field: String?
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
