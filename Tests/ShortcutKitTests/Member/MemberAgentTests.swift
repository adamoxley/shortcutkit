import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct MemberAgentTests {
    private let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000002")!)

    /// A model of your own with the agent field.
    @Entity(Member.Field.self)
    struct Contact {
        let id: Member.ID
        let name: String
        let agent: Member.Agent?
    }

    /// Spec: `Member.agent` is `MemberAgent` or null, with `assignable` and `mentionable` as required booleans. It is
    /// null for a person.
    @Test func anAgentMemberReadsItsTwoFlags() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.agent", in: .module))

        let member = try await testClient(transport).members(id).get()

        #expect(member.agent?.isAssignable == true)
        #expect(member.agent?.isMentionable == false)
        #expect(member.emailAddress == nil)
    }

    @Test func aPersonHasNoAgent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let member = try await testClient(transport).members(id).get()

        #expect(member.agent == nil)
    }

    @Test func aModelOfYourOwnCanReadTheAgentAndAsksForItByName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.agent", in: .module))

        let contact = try await testClient(transport).members(id).get(Contact.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name,agent"])
        #expect(contact.name == "Triage Agent")
        #expect(contact.agent?.isAssignable == true)
    }
}
