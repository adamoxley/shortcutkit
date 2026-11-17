import Foundation
import ShortcutKit
import Testing

@Suite struct ListMembersTests {
    private let summaryFields = "id,name,mention_name,email_address,role,disabled"
    private let summary: Fields<Member.Field> = [.name, .mentionName, .emailAddress, .role, .isDisabled]

    /// Spec: `GET /api/v4/{workspace-slug}/members`, operation `listMembers`, pages with `next_page_url`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response. How `fields` selects the embedded `teams` list is
    /// unconfirmed.
    @Test func aFirstPageDecodesIntoMembersWithTheirTeams() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        let page = try await testClient(transport).members.list(.fields(.all))

        #expect(page.items.map(\.name) == ["Ada Example", "Grace Example"])
        #expect(page.total == 4)
        #expect(page.nextCursor == "members-two")

        let ada = try #require(page.items.first)
        #expect(ada.mentionName == "ada")
        #expect(ada.emailAddress == "ada@example.test")
        #expect(ada.role == .admin)
        #expect(ada.isDisabled == false)
        #expect(ada.createdAt != nil)
        #expect(ada.updatedAt != nil)
        #expect(ada.uri?.absoluteString.hasSuffix("00000000-0000-4000-8000-000000000001") == true)
        #expect(ada.teams?.items.first?.name == "Platform")
        #expect(ada.teams?.total == 2)
        #expect(page.items.last?.emailAddress == nil)
    }

    @Test func withNoFieldsGivenOnlyTheBasicOnesAreAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        _ = try await testClient(transport).members.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/members", query: ["fields": "id,name,uri"])
    }

    @Test func aFirstPageSendsItsOptionsAndTheSelectedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        _ = try await testClient(transport).members.list(
            .fields(summary), limit: 25, order: .ascending(.name), disabled: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/members",
            query: [
                "limit": "25", "order_by": "name", "order_dir": "asc", "filter": "include_disabled",
                "fields": summaryFields,
            ]
        )
    }

    /// Spec: a request that carries a cursor may carry only `cursor` and `fields`; anything else is rejected with 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.second-page", in: .module))

        let page = try await testClient(transport).members.list(after: "members-two", .fields(summary))

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/members",
            query: ["cursor": "members-two", "fields": summaryFields]
        )
        #expect(page.items.map(\.name) == ["Katherine Example"])
        #expect(page.nextCursor == "members-three")
    }

    @Test(arguments: [0, -1, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                response: nil
            )
        ) {
            _ = try await testClient(transport).members.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `filter` is `exclude_disabled` by default and `include_disabled`.
    /// Observed: Fixtures/members/list.with-disabled.json, written from the spec shape.
    /// Discrepancy: not yet checked against a live response.
    @Test func aDisabledMemberAppearsOnlyWithTheIncludeFilter() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("filter=include_disabled") == true }),
            reply: try .fixture("members/list.with-disabled", in: .module)
        )
        transport.script(
            .init(),
            reply: .json(
                #"{"entities":[{"id":"00000000-0000-4000-8000-000000000001","name":"Ada Example","mention_name":"ada","#
                    + #""email_address":null,"role":"admin","disabled":false}]}"#
            )
        )
        let members = testClient(transport).members

        let without = try await members.list(.fields(summary))
        let with = try await members.list(.fields(summary), disabled: .include)

        #expect(without.items.contains { $0.isDisabled == true } == false)
        #expect(with.items.contains { $0.isDisabled == true })
        #expect(with.items.map(\.name) == ["Ada Example", "Former Example"])
    }

    @Test func aNotFoundMapsToNotFoundAndAnUnprocessableRequestToValidation() async throws {
        let notFound = MockTransport()
        notFound.script(.init(), reply: .json("{}", status: 404))
        let unprocessable = MockTransport()
        unprocessable.script(.init(), reply: .json("{}", status: 422))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(notFound).members.list()
        }
        await #expect(throws: ShortcutError.validation(fields: nil, response: .init(status: 422, message: nil))) {
            _ = try await testClient(unprocessable).members.list()
        }
    }

    /// Spec: the `Member` schema lists these fields, and the V4 `fields` parameter names them.
    /// Observed: Fixtures/members/entity.all-fields.json holds every field, written from the spec shape.
    /// Discrepancy: not yet checked against a live response. `agent` is not requested.
    @Test func everyFieldTheModelDecodesCanBeAskedForAndEveryRequestableFieldIsDecoded() throws {
        let data = try Fixture.data(named: "members/entity.all-fields", in: .module)
        let wrapper = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let keys = Set(try #require(wrapper["entity"] as? [String: Any]).keys)

        #expect(keys.subtracting(["entity_type"]) == Set(Member.Field.allCases.map(\.rawValue)))

        let member = try ResponseDecoder.make().decode(EntityResponse<Member.Selection>.self, from: data).entity

        #expect(member.name != nil)
        #expect(member.mentionName != nil)
        #expect(member.emailAddress != nil)
        #expect(member.role != nil)
        #expect(member.isDisabled != nil)
        #expect(member.createdAt != nil)
        #expect(member.updatedAt != nil)
        #expect(member.uri != nil)
        #expect(member.teams != nil)
    }
}
