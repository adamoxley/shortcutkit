import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct WorkflowTests {
    private let fullFields =
        "id,name,description,auto_assign_owner,"
        + "default_workflow_state,created_at,updated_at,teams,workflow_states"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/workflows` takes `limit`, `cursor`, `order_by` (`name`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `Workflow`. `description` is nullable. The `Workflow` schema has no `uri`.
    /// Observed: Fixtures/workflows/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflows/list", in: .module))

        let page = try await testClient(transport).workflows.list()

        #expect(page.items.map(\.name) == ["Standard", "Design"])
        #expect(page.nextCursor == "workflow-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/workflows", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflows/list", in: .module))

        let page = try await testClient(transport).workflows.list(.full)

        #expect(page.items[0].description == "The default flow.")
        #expect(page.items[0].autoAssignOwner == false)
        #expect(page.items[0].workflowStates.items.count == 1)
        #expect(page.items[0].teams.items.count == 1)
        #expect(page.items[1].description == nil)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflows/list", in: .module))

        _ = try await testClient(transport).workflows.list(limit: 5, order: .ascending(.name))

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflows/list", in: .module))

        _ = try await testClient(transport).workflows.list(after: "workflow-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/workflows",
            query: ["cursor": "workflow-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("workflows/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=workflow-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await workflow in testClient(transport).workflows.all(limit: 2) {
            names.append(workflow.name)
        }

        #expect(names == ["Standard", "Design"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "workflow-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflows/list", in: .module))

        let page = try await testClient(transport).workflows.list(WorkflowName.self)

        #expect(page.items.map(\.name) == ["Standard", "Design"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).workflows.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../teams/{team-public-id}/workflows` takes `limit`, `cursor`, `order_by` (`name`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `Workflow`.
    /// Observed: Fixtures/workflows/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aTeamsWorkflowsAreListedUnderTheTeam() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflows/list", in: .module))

        let page = try await testClient(transport).teams(
            Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)
        ).workflows.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/teams/00000000-0000-4000-8000-000000000b01/workflows",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/workflows/{workflow-public-id}` answers `{"entity": Workflow}`.
    /// Observed: Fixtures/workflows/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflows/entity", in: .module))

        let workflow = try await testClient(transport).workflows(Workflow.ID(500_000_327)).get(.full)

        #expect(workflow.name == "Standard")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/workflows/500000327",
            query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/workflows/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).workflows(Workflow.ID(1)).get()
        }
    }

    // MARK: - Teams and stories of a workflow

    /// Spec: `GET /api/v4/{workspace-slug}/workflows/{workflow-public-id}/teams` answers a page of `Team`, and
    /// `.../stories` a page of `Story`, ordered by `updated_at`, `position` or `created_at`.
    /// Observed: scripted empty pages, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aWorkflowsTeamsAreListedUnderTheWorkflow() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).workflows(Workflow.ID(500_000_327)).teams.list(limit: 2)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/workflows/500000327/teams",
            query: ["limit": "2", "fields": everyTeamField]
        )
    }

    @Test func aWorkflowsStoriesAreListedUnderTheWorkflow() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).workflows(Workflow.ID(500_000_327)).stories.list(
            limit: 5, order: .descending(.updatedAt), archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/workflows/500000327/stories",
            query: [
                "limit": "5", "order_by": "updated_at", "order_dir": "desc", "filter": "include_archived",
                "fields": everyStoryField,
            ]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a workflow's name.
@Entity(Workflow.Field.self)
private struct WorkflowName {
    let id: Workflow.ID
    let name: String
}
