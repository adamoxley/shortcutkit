import Foundation
import ShortcutKit
import Testing

private struct FieldValue: Encodable, Sendable, Equatable {
    let fieldID: String
    let valueID: String

    enum CodingKeys: String, CodingKey {
        case fieldID = "field_id"
        case valueID = "value_id"
    }
}

/// An update type used only to check how a list mutation reaches the wire.
private struct SampleUpdate<Element: Encodable & Sendable>: Encodable {
    var owners: CollectionMutation<Element> = .unchanged

    func encode(to encoder: any Encoder) throws {
        var body = UpdateBody(encoder)
        try body.write(owners, as: "owner_ids")
    }
}

@Suite struct CollectionMutationTests {
    @Test func anUntouchedListEncodesToNoKeys() throws {
        #expect(try json(SampleUpdate<Int>()) == "{}")
        #expect(CollectionMutation<Int>.unchanged.isUnchanged)
    }

    @Test func aReplacementAloneEncodesToItsKey() throws {
        let update = SampleUpdate(owners: .replace(with: [1, 2]))

        #expect(try json(update) == #"{"owner_ids":[1,2]}"#)
    }

    @Test func anAdditionAloneEncodesToItsKey() throws {
        let update = SampleUpdate(owners: .add([3]))

        #expect(try json(update) == #"{"owner_ids_add":[3]}"#)
    }

    @Test func aRemovalAloneEncodesToItsKey() throws {
        let update = SampleUpdate(owners: .remove([4]))

        #expect(try json(update) == #"{"owner_ids_remove":[4]}"#)
    }

    @Test func anAdditionAndARemovalTogetherEncodeToBothKeys() throws {
        let update = SampleUpdate(owners: CollectionMutation(additions: [3], removals: [4]))

        #expect(try json(update) == #"{"owner_ids_add":[3],"owner_ids_remove":[4]}"#)
    }

    @Test func aReplacementAndAnAdditionTogetherEncodeToBothKeysBecauseTheTypeDoesNotForbidIt() throws {
        let update = SampleUpdate(owners: CollectionMutation(replacement: [1], additions: [2]))

        #expect(try json(update) == #"{"owner_ids":[1],"owner_ids_add":[2]}"#)
    }

    @Test func anEmptyReplacementIsSentToEmptyTheList() throws {
        let update = SampleUpdate<Int>(owners: .replace(with: []))

        #expect(try json(update) == #"{"owner_ids":[]}"#)
        #expect(!CollectionMutation<Int>.replace(with: []).isUnchanged)
    }

    @Test func itWorksWithUUIDEntries() throws {
        let id = UUID(uuidString: "00000000-0000-4000-8000-000000000001")!
        let update = SampleUpdate(owners: .add([id]))

        #expect(try json(update) == #"{"owner_ids_add":["00000000-0000-4000-8000-000000000001"]}"#)
    }

    @Test func itWorksWithStructuredEntries() throws {
        let update = SampleUpdate(owners: .add([FieldValue(fieldID: "f1", valueID: "v1")]))

        #expect(try json(update) == #"{"owner_ids_add":[{"field_id":"f1","value_id":"v1"}]}"#)
    }

    @Test func changesCompareByTheirParts() {
        #expect(CollectionMutation.add([1]) == CollectionMutation.add([1]))
        #expect(CollectionMutation.add([1]) != CollectionMutation.remove([1]))
    }

    private func json(_ update: some Encodable) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys

        return String(data: try encoder.encode(update), encoding: .utf8) ?? ""
    }
}
