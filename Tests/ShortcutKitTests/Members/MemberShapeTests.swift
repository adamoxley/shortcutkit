import Foundation
import ShortcutKit
import Testing

@Suite struct MemberShapeTests {
    private let id = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

    /// Spec: `MemberSlim` requires `entity_type`, `id`, `name` and `uri`.
    /// Observed: a live workspace embeds members as `member:slim` with `entity_type`, `id`, `name` and `uri`.
    /// Discrepancy: none known.
    @Test func withNoShapeGivenTheResultIsSlimAsTheAPIDefinesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let member = try await testClient(transport).members(id).get()

        let name: String = member.name
        #expect(name == "Ada Example")
        #expect(member.uri.absoluteString.hasPrefix("https://api.app.shortcut.com/api/v4/acme/members/"))
        expectRequest(transport.requests.first, query: ["fields": "id,name,uri"])
    }

    /// Spec: `Member` declares no required fields, but every property but `email_address` and `agent` is not
    /// nullable, and leaving `fields` out returns all of them.
    /// Observed: a live workspace returned every property on its only member, so a member with no email was not seen.
    /// Discrepancy: the fixture is written from the spec shape and not recorded.
    @Test func fullHoldsNonOptionalValuesAndLeavesTheFieldsParameterOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let member = try await testClient(transport).members(id).get(.full)

        let name: String = member.name
        let role: Member.Role = member.role
        let createdAt: Date = member.createdAt
        let teams = member.teams.items

        #expect(name == "Ada Example")
        #expect(role == .admin)
        #expect(createdAt.timeIntervalSince1970 > 0)
        #expect(teams.first?.name == "Platform")
        #expect(member.emailAddress == "ada@example.test")
        expectRequest(transport.requests.first, query: [:])
    }

    @Test func fullFailsWhenTheResponseLeavesOutAField() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                #"{"entity":{"id":"00000000-0000-4000-8000-000000000001","name":"Ada","role":"admin","disabled":false}}"#
            )
        )

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).members(id).get(.full)
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }

    @Test func fieldsAsksForOnlyThoseAndEveryPropertyButIDIsOptional() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"entity":{"id":"00000000-0000-4000-8000-000000000001","disabled":false}}"#))

        let member = try await testClient(transport).members(id).get(.fields([.isDisabled]))

        #expect(member.isDisabled == false)
        #expect(member.name == nil)
        expectRequest(transport.requests.first, query: ["fields": "id,disabled"])
    }

    @Test func aNullEmailIsNilOnFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        let page = try await testClient(transport).members.list(.full)

        #expect(page.items.map(\.emailAddress) == ["ada@example.test", nil])
    }

    @Test func aPageOfSlimsPagesByCursorWithTheShapesFields() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("members/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-two") == true }),
            reply: try .fixture("members/list.second-page", in: .module))

        let client = testClient(transport)
        let first = try await client.members.list(limit: 2)
        let second = try await client.members.list(after: try #require(first.nextCursor))

        #expect(second.items.map(\.name) == ["Katherine Example"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": "id,name,uri"])
        expectRequest(transport.requests[1], query: ["cursor": "members-two", "fields": "id,name,uri"])
    }

    @Test func aConsumersOwnModelDeclaresItsFieldsAndGetDecodesIntoIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))

        let member = try await testClient(transport).members(id).get(NamesOnly.self)

        #expect(member.name == "Ada Example")
        #expect(member.mentionName == "ada")
        expectRequest(transport.requests.first, query: ["fields": "id,name,mention_name"])
    }

    @Test func aConsumersOwnModelWorksForListAndNextPageWithSortingAndLimit() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("members/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-two") == true }),
            reply: try .fixture("members/list.second-page", in: .module))
        let members = testClient(transport).members

        let first = try await members.list(NamesOnly.self, limit: 2, order: .ascending(.name))
        let second = try await members.list(after: try #require(first.nextCursor), NamesOnly.self)

        #expect(first.items.map(\.name) == ["Ada Example", "Grace Example"])
        #expect(second.items.map(\.mentionName) == ["kat"])
        expectRequest(
            transport.requests[0],
            query: ["limit": "2", "order_by": "name", "order_dir": "asc", "fields": "id,name,mention_name"])
        expectRequest(transport.requests[1], query: ["cursor": "members-two", "fields": "id,name,mention_name"])
    }

    @Test func aConsumersOwnModelWorksForAll() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("members/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-two") == true }),
            reply: try .fixture("members/list.second-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=members-three") == true }),
            reply: try .fixture("members/list.third-page", in: .module))

        var names: [String] = []
        for try await member in testClient(transport).members.all(NamesOnly.self, order: .descending(.name)) {
            names.append(member.name)
        }

        #expect(names == ["Ada Example", "Grace Example", "Katherine Example", "Margaret Example"])
        #expect(transport.requests.count == 3)
    }

    @Test func theResultOfEveryShapeHasAMemberID() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/entity.all-fields", in: .module))
        let member = testClient(transport).members(id)

        let ids: [Member.ID] = [
            try await member.get().id,
            try await member.get(.full).id,
            try await member.get(.fields([.name])).id,
            try await member.get(NamesOnly.self).id,
        ]

        #expect(ids == Array(repeating: id, count: 4))
    }

    @Test func theBuiltInModelsDeclareTheirFields() {
        #expect(Member.Slim.fields.names == ["id", "name", "uri"])
        #expect(Member.Full.fields.names == nil)
    }
}

/// A model a consumer defines for itself: it declares its fields and decodes them with the SDK's field enum.
private struct NamesOnly: FieldsModel {
    static var fields: Fields<Member.Field> { [.name, .mentionName] }

    let id: Member.ID
    let name: String
    let mentionName: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Member.Field.self)

        id = try container.decode(Member.ID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        mentionName = try container.decode(String.self, forKey: .mentionName)
    }
}
