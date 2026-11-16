import Foundation
import ShortcutKit
import Testing

/// An update type used only to check how mutations reach the wire.
private struct SampleUpdate: Encodable {
    var name: Mutation<String> = .unchanged
    var archived: Mutation<Bool> = .unchanged
    var deadline: NullableMutation<String> = .unchanged
    var estimate: NullableMutation<Int> = .unchanged

    func encode(to encoder: any Encoder) throws {
        var body = UpdateBody(encoder)
        try body.write(name, as: "name")
        try body.write(archived, as: "archived")
        try body.write(deadline, as: "deadline")
        try body.write(estimate, as: "estimate")
    }
}

@Suite struct MutationTests {
    @Test func anUpdateWithNothingChangedSendsNoFields() throws {
        #expect(try json(SampleUpdate()) == "{}")
    }

    @Test func aSetFieldIsSentAndAnUntouchedOneIsAbsent() throws {
        let update = SampleUpdate(name: .set("New"))

        #expect(try json(update) == #"{"name":"New"}"#)
    }

    @Test func aClearedNullableFieldIsSentAsNullAndOthersAreUntouched() throws {
        let update = SampleUpdate(name: .set("New"), deadline: .clear)

        #expect(try json(update) == #"{"deadline":null,"name":"New"}"#)
    }

    @Test func aNullableFieldCanBeSetAsWellAsCleared() throws {
        let update = SampleUpdate(deadline: .set("2026-11-13"), estimate: .clear)

        #expect(try json(update) == #"{"deadline":"2026-11-13","estimate":null}"#)
    }

    @Test func aSetFalseOrZeroIsSentAndNotTreatedAsAbsent() throws {
        let update = SampleUpdate(archived: .set(false), estimate: .set(0))

        #expect(try json(update) == #"{"archived":false,"estimate":0}"#)
    }

    @Test func changesCompareByTheirValue() {
        #expect(Mutation.set(1) == Mutation.set(1))
        #expect(Mutation.set(1) != Mutation.unchanged)
        #expect(NullableMutation<Int>.clear == NullableMutation<Int>.clear)
        #expect(NullableMutation.set("a") != NullableMutation.clear)
    }

    @Test func changesAreSendable() {
        let mutation: any Sendable = Mutation.set("x")
        let nullable: any Sendable = NullableMutation<String>.clear

        #expect(mutation is Mutation<String>)
        #expect(nullable is NullableMutation<String>)
    }

    private func json(_ update: SampleUpdate) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys

        return String(data: try encoder.encode(update), encoding: .utf8) ?? ""
    }
}
