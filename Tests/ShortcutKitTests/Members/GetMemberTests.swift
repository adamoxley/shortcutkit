import Foundation
import ShortcutKit
import Testing

@Suite struct GetMemberTests {
    private let summary: Fields<Member.Field> = [.name, .mentionName, .emailAddress, .role, .isDisabled]

    private let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

    /// Spec: `GET /api/v4/{workspace-slug}/members/{member-public-id}`, operation `getMember`, answers
    /// `{"entity": {...}}`, and the member id is a UUID.
    /// Observed: Fixtures/members/entity.all-fields.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aMemberDecodesIntoAnEntity() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let member = try await testClient(transport).members(id).get(.fields(.all))

        #expect(member.id == id)
        #expect(member.name == "Ada Example")
        #expect(member.mentionName == "ada")
        #expect(member.emailAddress == "ada@example.test")
        #expect(member.role == .admin)
        #expect(member.teams?.items.first?.name == "Platform")
    }

    @Test func theRequestAsksForTheMemberByIDAndTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        _ = try await testClient(transport).members(id).get(.fields(summary))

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

    @Test func withNoFieldsGivenOnlyTheBasicOnesAreAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        _ = try await testClient(transport).members(id).get()

        expectRequest(transport.requests.first, query: ["fields": "id,name,uri"])
    }

    @Test func allLeavesTheFieldsParameterOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        _ = try await testClient(transport).members(id).get(.fields(.all))

        expectRequest(transport.requests.first, query: [:])
    }

    @Test func aFieldThatWasNotAskedForReadsAsNil() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"entity":{"id":"00000000-0000-4000-8000-000000000001","name":"Only a name"}}"#))

        let member = try await testClient(transport).members(id).get(.fields([.name]))

        #expect(member.name == "Only a name")
        #expect(member.emailAddress == nil)
        #expect(member.teams == nil)
    }

    @Test func aMissingMemberMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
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
