import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct KeyedMemberModelTests {
    private let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

    /// A property named differently from its field reads the field its `@Key` names, and the request asks for that
    /// field under the API's name.
    @Test func aKeyedPropertyReadsTheFieldItNamesAndTheRequestAsksForIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let contact = try await testClient(transport).members(id).get(MemberHandle.self)

        expectRequest(transport.requests.first, query: ["fields": "id,mention_name,email_address"])
        #expect(contact.id == id)
        #expect(contact.handle == "ada")
        #expect(contact.contactAddress == "ada@example.test")
    }

    @Test func twoPropertiesMayReadTheSameFieldAndItIsRequestedOnce() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let member = try await testClient(transport).members(id).get(MemberTwice.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(member.name == "Ada Example")
        #expect(member.displayName == "Ada Example")
    }

    @Test func aKeyedPropertyForANullableFieldIsOptionalAndReadsNil() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"entity":{"id":"00000000-0000-4000-8000-000000000001","email_address":null}}"#))

        let contact = try await testClient(transport).members(id).get(MemberHandleOnlyEmail.self)

        #expect(contact.contactAddress == nil)
    }
}

@Entity(Member.Field.self)
private struct MemberHandle {
    let id: Member.ID
    @Key(Member.Field.mentionName) let handle: String
    @Key(Member.Field.emailAddress) let contactAddress: String?
}

@Entity(Member.Field.self)
private struct MemberTwice {
    let id: Member.ID
    let name: String
    @Key(Member.Field.name) let displayName: String
}

@Entity(Member.Field.self)
private struct MemberHandleOnlyEmail {
    let id: Member.ID
    @Key(Member.Field.emailAddress) let contactAddress: String?
}
