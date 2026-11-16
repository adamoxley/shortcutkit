import Foundation
import ShortcutKit
import Testing

@Suite struct MemberTests {
    private let decoder = ResponseDecoder.make()

    /// Spec: the `Member` schema declares no required fields, and `email_address` can be null.
    /// Observed: Fixtures/members/summary.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response, so the role values are unconfirmed.
    @Test func aMemberDecodesWithANullEmailAndAnUnrecognisedRole() throws {
        let member = try decoder.decode(Member.Entity.self, from: Fixture.data(named: "members/summary", in: .module))

        #expect(member.id == Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!))
        #expect(member.name == "Ada Example")
        #expect(member.mentionName == "ada")
        #expect(member.emailAddress == nil)
        #expect(member.role == .unknown("contractor"))
        #expect(member.isDisabled == false)
    }

    @Test func aKnownRoleDecodesToItsCase() throws {
        let member = try decoder.decode(
            Member.Entity.self, from: Data(#"{"id":"00000000-0000-4000-8000-000000000001","role":"admin"}"#.utf8))

        #expect(member.role == .admin)
    }

    /// Spec: a slim member requires `entity_type`, `id`, `name` and `uri`.
    /// Observed: Fixtures/members/reference.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aSlimMemberDecodesIntoAReference() throws {
        let reference = try decoder.decode(
            Member.Reference.self, from: Fixture.data(named: "members/reference", in: .module))

        #expect(reference.id.rawValue == UUID(uuidString: "00000000-0000-4000-8000-000000000002"))
        #expect(reference.name == "Grace Example")
    }

    @Test func aReferenceWithoutANameStillDecodes() throws {
        let reference = try decoder.decode(
            Member.Reference.self, from: Data(#"{"id":"00000000-0000-4000-8000-000000000002"}"#.utf8))

        #expect(reference.name == nil)
    }

    @Test func aMemberWithoutAnIdFails() {
        #expect(throws: DecodingError.self) {
            _ = try decoder.decode(Member.Entity.self, from: Data(#"{"name":"No Id"}"#.utf8))
        }
    }

    @Test func aMemberIdIsABareUUIDStringOnTheWire() throws {
        let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000003")!)

        let encoded = try #require(String(bytes: try JSONEncoder().encode(id), encoding: .utf8))
        let decoded = try JSONDecoder().decode(Member.ID.self, from: Data(encoded.utf8))

        #expect(encoded == #""00000000-0000-4000-8000-000000000003""#)
        #expect(decoded == id)
    }

    @Test func theRoleEncodesBackToTheStringItCameFrom() throws {
        let encoded = try JSONEncoder().encode(Member.Role.unknown("contractor"))

        #expect(String(bytes: encoded, encoding: .utf8) == #""contractor""#)
    }

    @Test func theSummaryPresetAsksForTheFieldsThatDescribeAMember() {
        #expect(
            Fields<Member.Field>.summary.names == ["id", "name", "mention_name", "email_address", "role", "disabled"])
    }

    @Test func theBasicPresetIsTheName() {
        #expect(Fields<Member.Field>.basic.names == ["id", "name"])
    }

    @Test func aFieldIsSentUnderTheNameTheAPIUses() {
        let fields: Fields<Member.Field> = [.isDisabled, .emailAddress]

        #expect(fields.names == ["id", "email_address", "disabled"])
    }
}
