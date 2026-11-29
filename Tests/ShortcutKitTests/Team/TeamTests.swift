import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct TeamTests {
    private let fullFields =
        "id,name,description,archived,mention_name,color,color_key,card_aging_mode,"
        + "card_aging_threshold_days,default_workflow,created_at,updated_at,app_url,uri,members,workflows"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/teams` takes `limit`, `cursor`, `order_by` (`name`, `updated_at`), `order_dir`,
    /// `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers a page of `Team`. `card_aging_mode`, `card_aging_threshold_days`, `color`, `color_key` and `mention_name` are nullable.
    /// Observed: Fixtures/teams/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).teams.list()

        #expect(page.items.map(\.name) == ["Platform", "Design"])
        #expect(page.nextCursor == "team-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/teams", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).teams.list(.full)

        #expect(page.items[0].mentionName == "platform")
        #expect(page.items[0].colorKey == .blue)
        #expect(page.items[0].cardAgingMode == .gradual)
        #expect(page.items[0].cardAgingThresholdDays == 14)
        #expect(page.items[0].members.items.count == 1)
        #expect(page.items[1].colorKey == nil)
        #expect(page.items[1].color == nil)
        #expect(page.items[1].archived)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        _ = try await testClient(transport).teams.list(limit: 5, order: .ascending(.name), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        _ = try await testClient(transport).teams.list(after: "team-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/teams",
            query: ["cursor": "team-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("teams/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=team-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await team in testClient(transport).teams.all(limit: 2) {
            names.append(team.name)
        }

        #expect(names == ["Platform", "Design"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "team-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).teams.list(TeamName.self)

        #expect(page.items.map(\.name) == ["Platform", "Design"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).teams.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../epics/{epic-public-id}/teams`, `.../iterations/{id}/teams`, `.../objectives/{id}/teams` and `.../members/{id}/teams` take the same parameters as `GET /teams` and answer a page of `Team`.
    /// Observed: Fixtures/teams/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anEpicsTeamsAreListedUnderTheEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).teams.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/epics/101/teams",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: as above.
    /// Observed: Fixtures/teams/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anIterationsTeamsAreListedUnderTheIteration() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).iterations(Iteration.ID(7)).teams.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/iterations/7/teams",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: `GET /api/v4/{workspace-slug}/iterations/{iteration-public-id}/associated-teams` takes `limit`, `cursor`,
    /// `order_by` (`name`, `updated_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and `fields`, and
    /// answers a page of `Team`: the teams that own stories in the iteration but are not associated with it.
    /// Observed: on the sandbox, iterations 75 and 77 each answer one team, "A O's Team", while their own `teams` list is
    /// empty, so these are the teams of the stories and not the iteration's. An unknown iteration is 404 and an option
    /// outside the values above is 400. Fixtures/teams/list.json is used as the response.
    /// Discrepancy: none known.
    @Test func anIterationsAssociatedTeamsAreListedUnderTheIteration() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).iterations(Iteration.ID(7)).associatedTeams.list(
            limit: 2, order: .ascending(.name), archived: .include)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/iterations/7/associated-teams",
            query: [
                "limit": "2", "order_by": "name", "order_dir": "asc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    /// Spec: as above.
    /// Observed: Fixtures/teams/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anObjectivesTeamsAreListedUnderTheObjective() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(9)).teams.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/objectives/9/teams",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: as above.
    /// Observed: Fixtures/teams/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aMembersTeamsAreListedUnderTheMember() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).members(
            Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
        ).teams.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/members/00000000-0000-4000-8000-000000000001/teams",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/teams/{team-public-id}` answers `{"entity": Team}`.
    /// Observed: Fixtures/teams/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/entity", in: .module))

        let team = try await testClient(transport).teams(Self.id).get(.full)

        #expect(team.name == "Platform")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/teams/00000000-0000-4000-8000-000000000b01",
            query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/teams/00000000-0000-4000-8000-000000000b09", status: 404,
                    message: nil))
        ) {
            _ = try await testClient(transport).teams(
                Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b09")!)
            ).get()
        }
    }

    // MARK: - Members and stories of a team

    /// Spec: `GET /api/v4/{workspace-slug}/teams/{team-public-id}/members` takes `limit`, `cursor`, `order_by`
    /// (`name`), `order_dir`, `filter` (`exclude_disabled`, `include_disabled`) and `fields`, and answers a page of
    /// `Member`. `GET .../teams/{team-public-id}/stories` answers a page of `Story`, ordered by `updated_at`,
    /// `position` or `created_at`.
    /// Observed: scripted empty pages, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aTeamsMembersAreListedUnderTheTeam() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        let page = try await testClient(transport).teams(Self.id).members.list(
            limit: 5, order: .ascending(.name), disabled: .include)

        #expect(page.items.isEmpty)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/teams/00000000-0000-4000-8000-000000000b01/members",
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_disabled",
                "fields": everyMemberField,
            ]
        )
    }

    @Test func aTeamsStoriesAreListedUnderTheTeam() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).teams(Self.id).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/teams/00000000-0000-4000-8000-000000000b01/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
    private static let id = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)
}

/// A model of the tests' own: just a team's name.
@Entity(Team.Field.self)
private struct TeamName {
    let id: Team.ID
    let name: String
}
