import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing

@testable import ShortcutKitMacros

@Suite struct EntityMacroTests {
    private let macros: [String: any Macro.Type] = ["Entity": EntityMacro.self]

    @Test func itWritesFieldsAndADecoderFromTheStoredProperties() {
        assertMacroExpansion(
            """
            @Entity(Member.Field.self)
            struct MemberContact {
                let id: Member.ID
                let name: String
                let emailAddress: String?
            }
            """,
            expandedSource: """
                struct MemberContact {
                    let id: Member.ID
                    let name: String
                    let emailAddress: String?

                    static var fields: Fields<Member.Field> {
                        Fields(Member.Field.name, Member.Field.emailAddress)
                    }

                    init(from decoder: any Decoder) throws {
                        let container = try FieldContainer<Member.Field>(decoder)
                        self.id = try container.decode(Member.Field.id)
                        self.name = try container.decode(Member.Field.name)
                        self.emailAddress = try container.decode(Member.Field.emailAddress)
                    }
                }
                """,
            macros: macros
        )
    }

    @Test func aModelWithoutAnIDIsRejected() {
        assertMacroExpansion(
            """
            @Entity(Member.Field.self)
            struct NoID {
                let name: String
            }
            """,
            expandedSource: """
                struct NoID {
                    let name: String
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "A model needs an `id` property, because every request asks for it.", line: 1, column: 1)
            ],
            macros: macros
        )
    }

    @Test func aPropertyWithADefaultValueIsNotRead() {
        assertMacroExpansion(
            """
            @Entity(Member.Field.self)
            struct WithDefault {
                let id: Member.ID
                let label: String = "x"
            }
            """,
            expandedSource: """
                struct WithDefault {
                    let id: Member.ID
                    let label: String = "x"

                    static var fields: Fields<Member.Field> {
                        Fields()
                    }

                    init(from decoder: any Decoder) throws {
                        let container = try FieldContainer<Member.Field>(decoder)
                        self.id = try container.decode(Member.Field.id)
                    }
                }
                """,
            macros: macros
        )
    }

    @Test func aKeyedPropertyReadsTheFieldItNamesAndTwoPropertiesOnTheSameFieldRequestItOnce() {
        assertMacroExpansion(
            """
            @Entity(Member.Field.self)
            struct Contact {
                let id: Member.ID
                let name: String
                @Key(Member.Field.mentionName) let handle: String
                @Key(Member.Field.name) let title: String
            }
            """,
            expandedSource: """
                struct Contact {
                    let id: Member.ID
                    let name: String
                    let handle: String
                    let title: String

                    static var fields: Fields<Member.Field> {
                        Fields(Member.Field.name, Member.Field.mentionName)
                    }

                    init(from decoder: any Decoder) throws {
                        let container = try FieldContainer<Member.Field>(decoder)
                        self.id = try container.decode(Member.Field.id)
                        self.name = try container.decode(Member.Field.name)
                        self.handle = try container.decode(Member.Field.mentionName)
                        self.title = try container.decode(Member.Field.name)
                    }
                }
                """,
            macros: macros.merging(["Key": KeyMacro.self]) { $1 }
        )
    }

    @Test func aStringKeyIsRejectedBecauseAModelNamesAField() {
        assertMacroExpansion(
            """
            @Entity(Member.Field.self)
            struct Contact {
                let id: Member.ID
                @Key("mention_name") let handle: String
            }
            """,
            expandedSource: """
                struct Contact {
                    let id: Member.ID
                    let handle: String
                }
                """,
            diagnostics: [
                .init(
                    message: "A model's `@Key` names a field, such as `@Key(Member.Field.mentionName)`, not a string.",
                    line: 1, column: 1)
            ],
            macros: macros.merging(["Key": KeyMacro.self]) { $1 }
        )
    }

    @Test func idCannotHaveAKey() {
        assertMacroExpansion(
            """
            @Entity(Member.Field.self)
            struct Contact {
                @Key(Member.Field.name) let id: Member.ID
            }
            """,
            expandedSource: """
                struct Contact {
                    let id: Member.ID
                }
                """,
            diagnostics: [
                .init(message: "`id` is always read from the field `id`, so it cannot have a `@Key`.", line: 1, column: 1)
            ],
            macros: macros.merging(["Key": KeyMacro.self]) { $1 }
        )
    }
}
