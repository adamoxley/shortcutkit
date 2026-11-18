import Foundation
import ShortcutKit
import Testing

@Suite struct FieldsTests {
    private enum Field: FieldNamespace {
        static let id = FieldDescriptor<Field, Int>("id")
        static let name = FieldDescriptor<Field, String>("name")
        static let description = FieldDescriptor<Field, String?>("description")
        static let owners = FieldDescriptor<Field, [String]>("owners")
        static let epicState = FieldDescriptor<Field, String>("epic_state")
    }

    @Test func aSelectionAsksForIDFirstAndTheRestInTheOrderGiven() {
        let fields = Fields<Field>(Field.owners, Field.name)

        #expect(fields.names == ["id", "owners", "name"])
        #expect(fields.queryItem == URLQueryItem(name: "fields", value: "id,owners,name"))
    }

    @Test func idIsAddedWhenNotNamedAndNotRepeatedWhenNamed() {
        let without = Fields<Field>(Field.name)
        let with = Fields<Field>(Field.id, Field.name)

        #expect(without.names == ["id", "name"])
        #expect(with.names == ["id", "name"])
    }

    @Test func aFieldNamedTwiceIsSentOnce() {
        #expect(Fields<Field>(Field.name, Field.name).names == ["id", "name"])
    }

    @Test func aFieldIsSentUnderTheNameTheAPIUses() {
        #expect(Fields<Field>(Field.epicState).names == ["id", "epic_state"])
    }

    @Test func fieldsOfDifferentValueTypesCanBeAskedForTogether() {
        let fields = Fields<Field>(Field.name, Field.description, Field.owners)

        #expect(fields.names == ["id", "name", "description", "owners"])
    }

    @Test func anEmptySelectionAsksForOnlyTheID() {
        #expect(Fields<Field>().names == ["id"])
    }

    @Test func allLeavesTheParameterOut() {
        let fields = Fields<Field>.all

        #expect(fields.names == nil)
        #expect(fields.queryItem == nil)
        #expect(fields.queryItems.isEmpty)
    }

    @Test func twoSelectionsAreEqualWhenTheyAskForTheSameFieldsInTheSameOrder() {
        #expect(Fields<Field>(Field.name, Field.owners) == Fields<Field>(Field.name, Field.owners))
        #expect(Fields<Field>(Field.name, Field.owners) != .all)
    }
}
