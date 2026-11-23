import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ObjectiveOwnersTests {
    /// Spec: `GET /api/v4/{workspace-slug}/objectives/{objective-public-id}/owners` takes `limit`, `cursor`, `order_by`
    /// (`name`), `order_dir`, `filter` (`exclude_disabled`, `include_disabled`) and `fields`, and answers a page of
    /// `Member`.
    /// Observed: Fixtures/members/list.first-page.json, written from the spec shape and not recorded. A live workspace
    /// answers `entities: []` for an objective with no owners.
    /// Discrepancy: none known.
    @Test func anObjectivesOwnersAreFullMembersListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.first-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).owners.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/objectives/901/owners",
            query: ["fields": everyMemberField]
        )
        #expect(page.items.map(\.name) == ["Ada Example", "Grace Example"])
        #expect(page.nextCursor != nil)
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.second-page", in: .module))

        _ = try await testClient(transport).objectives(Objective.ID(901)).owners.list(
            limit: 5, order: .ascending(.name), disabled: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_disabled",
                "fields": everyMemberField,
            ]
        )
    }

    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.second-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).owners.list(after: "owners-two")

        expectRequest(transport.requests.first, query: ["cursor": "owners-two", "fields": everyMemberField])
        #expect(page.items.map(\.name) == ["Katherine Example"])
    }

    @Test func allFollowsEveryPage() async throws {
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
        for try await owner in testClient(transport).objectives(Objective.ID(901)).owners.all(limit: 2) {
            names.append(owner.name)
        }

        #expect(names.first == "Ada Example")
        #expect(names.count >= 3)
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": everyMemberField])
        expectRequest(transport.requests[1], query: ["cursor": "members-two", "fields": everyMemberField])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("members/list.second-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).owners.list(OwnerName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["Katherine Example"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(901)).owners.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingObjectiveMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/objectives/999/owners", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(999)).owners.list()
        }
    }
}

/// A model of the tests' own: just a member's name.
@Entity(Member.Field.self)
private struct OwnerName {
    let id: Member.ID
    let name: String
}
