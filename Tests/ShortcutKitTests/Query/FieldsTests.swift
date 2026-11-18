import Foundation
import ShortcutKit
import Testing

@Suite struct FieldsTests {
    private enum Field: String, QueryField {
        case id, name, description, owners
        case epicState = "epic_state"
    }

    @Test func aSelectionAsksForIDFirstAndTheRestInDeclarationOrder() {
        let fields: Fields<Field> = [.owners, .name]

        #expect(fields.names == ["id", "name", "owners"])
        #expect(fields.queryItem == URLQueryItem(name: "fields", value: "id,name,owners"))
    }

    @Test func idIsAddedWhenNotNamedAndNotRepeatedWhenNamed() {
        let without: Fields<Field> = [.name]
        let with: Fields<Field> = [.id, .name]

        #expect(without.names == ["id", "name"])
        #expect(with.names == ["id", "name"])
    }

    @Test func aFieldIsSentUnderTheNameTheAPIUses() {
        let fields: Fields<Field> = [.epicState]

        #expect(fields.names == ["id", "epic_state"])
    }

    @Test func anEmptySelectionAsksForOnlyTheID() {
        let fields = Fields<Field>([])

        #expect(fields.names == ["id"])
    }

    @Test func allLeavesTheParameterOut() {
        let fields = Fields<Field>.all

        #expect(fields.names == nil)
        #expect(fields.queryItem == nil)
    }

    @Test func everyFieldOfAnEnumCanBeAskedFor() {
        let fields = Fields(Field.allCases)

        #expect(fields.names == ["id", "name", "description", "owners", "epic_state"])
    }

    @Test func addingFieldsGivesAWiderSelection() {
        let fields = Fields<Field>([.name]).adding(.owners, .epicState)

        #expect(fields.names == ["id", "name", "owners", "epic_state"])
    }

    @Test func addingToAllStaysAll() {
        #expect(Fields<Field>.all.adding(.name) == .all)
    }

    @Test func twoSelectionsOfTheSameFieldsAreEqualWhateverTheOrder() {
        let first: Fields<Field> = [.name, .owners]
        let second: Fields<Field> = [.owners, .name]

        #expect(first == second)
        #expect(first != .all)
    }
}
