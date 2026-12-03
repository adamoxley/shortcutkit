import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkTeamsTests {
    private let fullFields =
        "id,name,description,archived,mention_name,color,color_key,card_aging_mode,"
        + "card_aging_threshold_days,default_workflow,created_at,updated_at,app_url,uri,members,workflows"
    private let workflow = Workflow.ID(500_000_005)
    private static let platform = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000f0001")!)
    private static let growth = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000f0002")!)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/teams/bulk` takes `{"teams": [...]}` with 1 to 100 items, each the same as a
    /// single create's body. It takes `limit`, `order_by` (`name`, `updated_at`), `order_dir`, `filter`
    /// (`exclude_archived`, `include_archived`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/teams/bulk-created.json, redacted from a live response. The page holds only the teams
    /// created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and creates none.
    /// The API accepts a mention name that another team already has.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachTeamIsSentUnderTeamsAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).teams.create([
            .init(name: "Platform", mentionName: "platform", workflowIDs: [workflow], description: "Platform work."),
            .init(name: "Growth", mentionName: "growth", workflowIDs: [workflow]),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/teams/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"teams":[{"description":"Platform work.","mention_name":"platform","name":"Platform",\
                "workflow_ids":[500000005]},{"mention_name":"growth","name":"Growth","workflow_ids":[500000005]}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.platform, Self.growth])
        #expect(page.items.map(\.name) == ["Platform", "Growth"])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).teams.create(
            [.init(name: "Platform", mentionName: "platform", workflowIDs: [workflow])], BulkTeamName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Platform", "Growth"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let teams = (0..<count).map {
            Team.Create(name: "Team \($0)", mentionName: "team-\($0)", workflowIDs: [workflow])
        }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "teams", reason: "must be 1 to 100 teams")], response: nil)
        ) {
            _ = try await testClient(transport).teams.create(teams)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aTeamOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "teams[1].name", reason: "must be 1 to 63 characters"),
                    .init(name: "teams[1].workflow_ids", reason: "must hold 1 to 100 workflows"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).teams.create([
                .init(name: "Fine", mentionName: "fine", workflowIDs: [workflow]),
                .init(name: "", mentionName: "x", workflowIDs: []),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 400))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "POST", path: "/api/v4/acme/teams/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).teams.create([
                .init(name: "Platform", mentionName: "platform", workflowIDs: [workflow])
            ])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/teams/bulk` takes `{"teams": [...]}` with 1 to 100 items, each an `id` and
    /// the fields of a single update. It takes the list parameters and answers 200 with a page of the updated teams.
    /// Observed: Fixtures/teams/bulk-updated.json, redacted from a live response. The page leaves out a team the
    /// update archived unless `filter=include_archived` is sent, which the SDK does only when asked to, which the
    /// SDK does only when asked to, and an id that is not a team answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/bulk-updated", in: .module))

        let page = try await testClient(transport).teams.update([
            .init(id: Self.platform, fields: .init(description: .set("Changed."), name: .set("Platform and growth"))),
            .init(id: Self.growth, fields: .init(archived: .set(true))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/teams/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"teams":[{"description":"Changed.","id":"00000000-0000-4000-8000-0000000f0001",\
                "name":"Platform and growth"},{"archived":true,"id":"00000000-0000-4000-8000-0000000f0002"}]}
                """
        )
        #expect(page.items.map(\.archived) == [false, true])
        #expect(page.items[0].name == "Platform and growth")
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/bulk-updated", in: .module))

        _ = try await testClient(transport).teams.update([.init(id: Self.platform, fields: .init())])

        expectRequest(
            transport.requests.first, json: #"{"teams":[{"id":"00000000-0000-4000-8000-0000000f0001"}]}"#)
    }

    @Test func archivedOnesAreOnThePageWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/bulk-updated", in: .module))

        _ = try await testClient(transport).teams.update([.init(id: Self.platform, fields: .init())], archived: .include)

        expectRequest(
            transport.requests.first,
            query: ["limit": "1", "filter": "include_archived", "fields": fullFields])
    }
    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { _ in Team.BulkUpdate(id: Self.platform, fields: Team.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "teams", reason: "must be 1 to 100 teams")], response: nil)
        ) {
            _ = try await testClient(transport).teams.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "teams[1].name", reason: "must be 1 to 63 characters")], response: nil)
        ) {
            _ = try await testClient(transport).teams.update([
                .init(id: Self.platform, fields: .init()), .init(id: Self.growth, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotATeamMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"message":"Invalid param: id=|00000000-0000-4000-8000-000000000001|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/teams/bulk", status: 422,
                    message: "Invalid param: id=|00000000-0000-4000-8000-000000000001|"))
        ) {
            _ = try await testClient(transport).teams.update([.init(id: Self.platform, fields: .init())])
        }
    }
}

/// A model of the tests' own: just a team's name.
@Entity(Team.Field.self)
private struct BulkTeamName {
    let id: Team.ID
    let name: String
}
