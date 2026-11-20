import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// A stored property of a request body, with its type as written.
private struct BodyProperty {
    let name: String
    let type: String
    let isOptional: Bool

    /// The key the API uses: the one named by `@Key("...")`, or else the name in snake_case, with an `ID` or `IDs`
    /// ending written as `_id` or `_ids`.
    let key: String
}

/// The text of `@Key("field_id")` on a property, or `nil` when it has none.
private func keyOverride(of variable: VariableDeclSyntax) -> String? {
    for attribute in variable.attributes {
        guard
            case .attribute(let attribute) = attribute,
            attribute.attributeName.trimmedDescription == "Key",
            let arguments = attribute.arguments?.as(LabeledExprListSyntax.self),
            let literal = arguments.first?.expression.as(StringLiteralExprSyntax.self),
            literal.segments.count == 1,
            case .stringSegment(let segment)? = literal.segments.first
        else {
            continue
        }

        return segment.content.text
    }

    return nil
}

/// The stored properties of a body: a `var` with a type, no default value and no accessors, that is not static.
private func properties(of declaration: some DeclGroupSyntax) -> [BodyProperty] {
    declaration.memberBlock.members.compactMap { member in
        guard
            let variable = member.decl.as(VariableDeclSyntax.self),
            variable.bindingSpecifier.tokenKind == .keyword(.var),
            !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) }),
            variable.bindings.count == 1,
            let binding = variable.bindings.first,
            binding.accessorBlock == nil,
            binding.initializer == nil,
            let type = binding.typeAnnotation?.type,
            let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
        else {
            return nil
        }

        return BodyProperty(
            name: name,
            type: type.trimmedDescription,
            isOptional: type.is(OptionalTypeSyntax.self),
            key: keyOverride(of: variable) ?? snakeCase(name))
    }
}

private func accessPrefix(of declaration: some DeclGroupSyntax) -> String {
    declaration.modifiers.contains { $0.name.tokenKind == .keyword(.public) } ? "public " : ""
}

/// `fooID` as `foo_id`, `fileIDs` as `file_ids` and `storyType` as `story_type`.
func snakeCase(_ name: String) -> String {
    let characters = Array(name)
    var result = ""
    var index = 0

    while index < characters.count {
        let character = characters[index]

        let isID = character == "I" && index + 1 < characters.count && characters[index + 1] == "D"
        let afterID = index + 2 < characters.count ? characters[index + 2] : nil
        let endsAcronym =
            afterID == nil || afterID == "s" && index + 3 == characters.count || afterID?.isUppercase == true

        if isID && endsAcronym {
            result += "_id"
            index += 2
        } else if character.isUppercase {
            result += (result.isEmpty ? "" : "_") + character.lowercased()
            index += 1
        } else {
            result.append(character)
            index += 1
        }
    }

    return result
}

/// `@UpdateFields` writes an update's `init` and the `write(to:)` that sends only the fields that changed.
///
/// Every property is a mutation, so the `init` gives each one a default of `.unchanged`, and `write(to:)` writes each
/// under its name in snake_case. Limits the update checks stay in the update itself.
public struct UpdateFieldsMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let properties = properties(of: declaration)
        let access = accessPrefix(of: declaration)

        let parameters = properties.map { "\($0.name): \($0.type) = .unchanged" }.joined(separator: ",\n    ")
        let assignments = properties.map { "self.\($0.name) = \($0.name)" }.joined(separator: "\n    ")
        let writes = properties.map { "try body.write(\($0.name), as: \"\($0.key)\")" }.joined(separator: "\n    ")

        return [
            """
            \(raw: access)init(
                \(raw: parameters)
            ) {
                \(raw: assignments)
            }
            """,
            """
            /// Writes the changed fields under the keys the API uses, and nothing else.
            func write(to body: inout UpdateBody) throws {
                \(raw: writes)
            }
            """,
        ]
    }
}

/// `@CreateFields` writes a create body's `init` and the `CodingKeys` that name each field as the API does.
///
/// A property of an optional type is optional in the `init`, and defaults to `nil`, so a field left out is left out of
/// the request. A property that is not optional is required. The keys are the names in snake_case.
public struct CreateFieldsMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let properties = properties(of: declaration)
        let access = accessPrefix(of: declaration)

        let parameters = properties
            .map { "\($0.name): \($0.type)\($0.isOptional ? " = nil" : "")" }
            .joined(separator: ",\n    ")
        let assignments = properties.map { "self.\($0.name) = \($0.name)" }.joined(separator: "\n    ")
        let cases = properties
            .map { $0.key == $0.name ? "case \($0.name)" : "case \($0.name) = \"\($0.key)\"" }
            .joined(separator: "\n    ")

        return [
            """
            \(raw: access)init(
                \(raw: parameters)
            ) {
                \(raw: assignments)
            }
            """,
            """
            private enum CodingKeys: String, CodingKey {
                \(raw: cases)
            }
            """,
        ]
    }
}
