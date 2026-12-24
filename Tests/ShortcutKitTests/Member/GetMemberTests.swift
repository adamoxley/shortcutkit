import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct GetMemberTests {

    private let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

    /// Spec: `GET /api/v4/{workspace-slug}/members/{member-public-id}`, operation `getMember`, answers
    /// `{"entity": {...}}`, and the member id is a UUID.
    /// Observed: Fixtures/members/entity.all-fields.json, written from the spec shape and not recorded.
    /// Discrepancy: none. Validated against the live API.
    @Test func aMemberDecodesIntoAnEntity() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let member = try await testClient(transport).members(id).get(.full)

        #expect(member.id == id)
        #expect(member.name == "Ada Example")
        #expect(member.mentionName == "ada")
        #expect(member.emailAddress == "ada@example.test")
        #expect(member.role == .admin)
        #expect(member.teams.items.first?.name == "Platform")
    }

    @Test func theRequestAsksForTheMemberByIDAndTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        _ = try await testClient(transport).members(id).get(MemberSummary.self)

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/members/00000000-0000-4000-8000-000000000001",
            query: ["fields": "id,name,mention_name,email_address,role,disabled"]
        )
    }

    @Test func theIDIsSentInLowerCaseAsTheAPIWritesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))
        let upper = Member.ID(UUID(uuidString: "ABCDEF01-0000-4000-8000-00000000000A")!)

        _ = try await testClient(transport).members(upper).get()

        expectRequest(transport.requests.first, path: "/api/v4/acme/members/abcdef01-0000-4000-8000-00000000000a")
    }

    @Test func withNoFieldsGivenEveryFieldIsAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        _ = try await testClient(transport).members(id).get()

        expectRequest(transport.requests.first, query: ["fields": everyMemberField])
    }

    @Test func allAsksForEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        _ = try await testClient(transport).members(id).get(.full)

        expectRequest(
            transport.requests.first,
            query: ["fields": "id,name,mention_name,email_address,role,disabled,created_at,updated_at,uri,teams,agent"])
    }

    @Test func aMissingMemberMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/members/00000000-0000-4000-8000-000000000001", status: 404,
                    message: nil))
        ) {
            _ = try await testClient(transport).members(id).get()
        }
    }

    @Test func aResponseWithoutAnEntityIsADecodingError() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"id":"00000000-0000-4000-8000-000000000001"}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).members(id).get()
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }
}
