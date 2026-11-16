import Foundation
import ShortcutKit
import Testing

@Suite struct IdentifierTests {
    @Test func epicAndStoryIdentifiersAreDifferentTypes() {
        #expect(ObjectIdentifier(Epic.ID.self) != ObjectIdentifier(Story.ID.self))
    }

    @Test func anIdentifierRoundTripsAsABareNumber() throws {
        let data = try JSONEncoder().encode(Epic.ID(12))

        #expect(String(data: data, encoding: .utf8) == "12")
        #expect(try JSONDecoder().decode(Epic.ID.self, from: data) == Epic.ID(12))
    }

    @Test func anIdentifierDecodesFromANumberInsideAnObject() throws {
        struct Holder: Decodable {
            let epic: Epic.ID
            let story: Story.ID
        }

        let holder = try JSONDecoder().decode(Holder.self, from: Data(#"{"epic":12,"story":34}"#.utf8))

        #expect(holder.epic.rawValue == 12)
        #expect(holder.story.rawValue == 34)
    }

    @Test func anIdentifierThatIsNotANumberFailsToDecode() {
        #expect(throws: DecodingError.self) {
            _ = try JSONDecoder().decode(Epic.ID.self, from: Data(#""twelve""#.utf8))
        }
    }

    @Test func anIdentifierWorksAsADictionaryKeyAndInASet() {
        let names: [Epic.ID: String] = [Epic.ID(1): "one", Epic.ID(2): "two"]

        #expect(names[Epic.ID(2)] == "two")
        #expect(Set([Story.ID(1), Story.ID(1), Story.ID(2)]).count == 2)
    }

    @Test func anIdentifierIsSendable() {
        let sendable: any Sendable = Epic.ID(1)

        #expect(sendable is Epic.ID)
    }

    @Test func anIdentifierDescribesItsRawValue() {
        #expect("\(Epic.ID(12))" == "12")
    }

    @Test func aUUIDIdentifierRoundTripsAsABareString() throws {
        enum Member {}

        let id = Identifier<Member, UUID>(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
        let data = try JSONEncoder().encode(id)

        #expect(String(data: data, encoding: .utf8) == #""00000000-0000-4000-8000-000000000001""#)
        #expect(try JSONDecoder().decode(Identifier<Member, UUID>.self, from: data) == id)
    }
}

@Suite struct UUIDIdentifierEncodingTests {
    @Test func aUUIDIdentifierIsEncodedInLowerCaseAsTheAPIWritesIt() throws {
        let id = Member.ID(UUID(uuidString: "ABCDEF01-0000-4000-8000-00000000000A")!)

        let encoded = try #require(String(bytes: try JSONEncoder().encode(id), encoding: .utf8))

        #expect(encoded == #""abcdef01-0000-4000-8000-00000000000a""#)
        #expect(try JSONDecoder().decode(Member.ID.self, from: Data(encoded.utf8)) == id)
    }
}
