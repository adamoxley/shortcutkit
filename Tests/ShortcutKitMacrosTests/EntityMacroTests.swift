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
                        [.name, .emailAddress]
                    }

                    init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: Member.Field.self)
                        self.id = try container.decode(Member.ID.self, forKey: .id)
                        self.name = try container.decode(String.self, forKey: .name)
                        self.emailAddress = try container.decodeIfPresent(String.self, forKey: .emailAddress)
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
                        []
                    }

                    init(from decoder: any Decoder) throws {
                        let container = try decoder.container(keyedBy: Member.Field.self)
                        self.id = try container.decode(Member.ID.self, forKey: .id)
                    }
                }
                """,
            macros: macros
        )
    }
}
