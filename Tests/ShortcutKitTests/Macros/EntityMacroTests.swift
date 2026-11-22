import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Entity(Member.Field.self)
private struct MemberContact {
    let id: Member.ID
    let name: String
    let emailAddress: String?
}

@Entity(Epic.Field.self)
private struct EpicCard {
    let id: Epic.ID
    let name: String
    let appURL: URL
    let archived: Bool
    let owners: EmbeddedList<Member.Slim>
    let deadline: Date?
}

@Suite struct EntityMacroTests {
    private let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

    @Test func theMacroWritesFieldsFromTheProperties() {
        #expect(MemberContact.fields.names == ["id", "name", "email_address"])
        #expect(Set(EpicCard.fields.names ?? []) == ["id", "name", "app_url", "owners", "archived", "deadline"])
    }

    @Test func theMacroWritesADecoderThatReadsThemAsTheyAreDeclared() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let contact = try await testClient(transport).members(id).get(MemberContact.self)

        #expect(contact.name == "Ada Example")
        #expect(contact.emailAddress == "ada@example.test")
        expectRequest(transport.requests.first, query: ["fields": "id,name,email_address"])
    }

    @Test func aNonOptionalPropertyThatIsMissingThrows() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"entity":{"id":"00000000-0000-4000-8000-000000000001"}}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).members(id).get(MemberContact.self)
        }
    }

    @Test func anEpicModelReadsEmbeddedListsAndDates() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/entity.all-fields", in: .module))

        let epic = try await testClient(transport).epics(Epic.ID(101)).get(EpicCard.self)

        #expect(epic.owners.items.first?.name == "Ada Example")
        #expect(epic.deadline == nil)
    }
}
