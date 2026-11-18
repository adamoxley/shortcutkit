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
}
