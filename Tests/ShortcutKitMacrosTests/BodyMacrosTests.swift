import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing

@testable import ShortcutKitMacros

@Suite struct BodyMacrosTests {
    private let macros: [String: any Macro.Type] = [
        "UpdateFields": UpdateFieldsMacro.self, "CreateFields": CreateFieldsMacro.self,
    ]

    @Test(arguments: [
        ("name", "name"), ("storyType", "story_type"), ("endDate", "end_date"), ("setPosition", "set_position"),
        ("externalID", "external_id"), ("fileIDs", "file_ids"), ("followerIDs", "follower_ids"),
        ("epicStateID", "epic_state_id"), ("requestedByID", "requested_by_id"), ("workflowStateID", "workflow_state_id"),
        ("customFieldValues", "custom_field_values"), ("iterationID", "iteration_id"),
    ])
    func aNameIsWrittenInSnakeCaseWithIDEndingsAsTheAPIWritesThem(name: String, key: String) {
        #expect(snakeCase(name) == key)
    }

    @Test func anUpdateGetsAnInitThatDefaultsEveryFieldToUnchangedAndAFunctionThatWritesEachKey() {
        assertMacroExpansion(
            """
            @UpdateFields
            public struct Update: Sendable {
                public var name: Mutation<String>
                public var deadline: NullableMutation<Date>
                public var followerIDs: CollectionMutation<Member.ID>
            }
            """,
            expandedSource: """
                public struct Update: Sendable {
                    public var name: Mutation<String>
                    public var deadline: NullableMutation<Date>
                    public var followerIDs: CollectionMutation<Member.ID>

                    public init(
                        name: Mutation<String> = .unchanged,
                        deadline: NullableMutation<Date> = .unchanged,
                        followerIDs: CollectionMutation<Member.ID> = .unchanged
                    ) {
                        self.name = name
                        self.deadline = deadline
                        self.followerIDs = followerIDs
                    }

                    /// Writes the changed fields under the keys the API uses, and nothing else.
                    func write(to body: inout UpdateBody) throws {
                        try body.write(name, as: "name")
                        try body.write(deadline, as: "deadline")
                        try body.write(followerIDs, as: "follower_ids")
                    }
                }
                """,
            macros: macros
        )
    }

    @Test func aCreateGetsAnInitWithRequiredAndOptionalFieldsAndKeysInSnakeCase() {
        assertMacroExpansion(
            """
            public struct Create: Encodable {
                public var name: String
                public var workflowStateID: WorkflowState.ID
                public var description: String?
            }
            """.replacingOccurrences(of: "public struct Create", with: "@CreateFields\npublic struct Create"),
            expandedSource: """
                public struct Create: Encodable {
                    public var name: String
                    public var workflowStateID: WorkflowState.ID
                    public var description: String?

                    public init(
                        name: String,
                        workflowStateID: WorkflowState.ID,
                        description: String? = nil
                    ) {
                        self.name = name
                        self.workflowStateID = workflowStateID
                        self.description = description
                    }

                    private enum CodingKeys: String, CodingKey {
                        case name
                        case workflowStateID = "workflow_state_id"
                        case description
                    }
                }
                """,
            macros: macros
        )
    }

    @Test func aKeyNamesTheWireKeyOfAPropertyWhoseKeyIsNotItsNameInSnakeCase() {
        assertMacroExpansion(
            """
            @CreateFields
            struct Assignment: Encodable {
                @Key("field_id") var field: CustomField.ID
                @Key("value_id") var value: CustomFieldValue.ID
                var note: String?
            }
            """,
            expandedSource: """
                struct Assignment: Encodable {
                    var field: CustomField.ID
                    var value: CustomFieldValue.ID
                    var note: String?

                    init(
                        field: CustomField.ID,
                        value: CustomFieldValue.ID,
                        note: String? = nil
                    ) {
                        self.field = field
                        self.value = value
                        self.note = note
                    }

                    private enum CodingKeys: String, CodingKey {
                        case field = "field_id"
                        case value = "value_id"
                        case note
                    }
                }
                """,
            macros: macros.merging(["Key": KeyMacro.self]) { $1 }
        )
    }

    @Test func aKeyIsReadByAnUpdateToo() {
        assertMacroExpansion(
            """
            @UpdateFields
            struct Update {
                @Key("display_name") var title: Mutation<String>
            }
            """,
            expandedSource: """
                struct Update {
                    var title: Mutation<String>

                    init(
                        title: Mutation<String> = .unchanged
                    ) {
                        self.title = title
                    }

                    /// Writes the changed fields under the keys the API uses, and nothing else.
                    func write(to body: inout UpdateBody) throws {
                        try body.write(title, as: "display_name")
                    }
                }
                """,
            macros: macros.merging(["Key": KeyMacro.self]) { $1 }
        )
    }

    @Test func aStaticPropertyAComputedPropertyAndALetAreNotFields() {
        assertMacroExpansion(
            """
            @UpdateFields
            struct Update {
                static var shared: Mutation<String> = .unchanged
                var name: Mutation<String>
                var summary: String { "" }
                let constant = 1
            }
            """,
            expandedSource: """
                struct Update {
                    static var shared: Mutation<String> = .unchanged
                    var name: Mutation<String>
                    var summary: String { "" }
                    let constant = 1

                    init(
                        name: Mutation<String> = .unchanged
                    ) {
                        self.name = name
                    }

                    /// Writes the changed fields under the keys the API uses, and nothing else.
                    func write(to body: inout UpdateBody) throws {
                        try body.write(name, as: "name")
                    }
                }
                """,
            macros: macros
        )
    }
}
