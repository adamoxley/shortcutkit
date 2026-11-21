import Foundation
import ShortcutKit
import Testing

@Suite struct WorkflowStateTests {
    private let slimFields =
        "id,name,description,type,position,color,verb,num_stories,num_story_templates,created_at,updated_at"
    private let fullFields =
        "id,name,description,type,position,color,"
        + "verb,num_stories,num_story_templates,workflow,created_at,updated_at"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/workflow-states` takes `limit`, `cursor`, `order_by` (`position`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `WorkflowState`. `color` and `verb` are nullable. The `WorkflowState` schema has no `uri` or `workflow_name`.
    /// Observed: Fixtures/workflow-states/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsSlimByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/list", in: .module))

        let page = try await testClient(transport).workflowStates.list()

        #expect(page.items.map(\.name) == ["Backlog", "To Do"])
        #expect(page.nextCursor == "state-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/workflow-states", query: ["fields": slimFields]
        )
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/list", in: .module))

        let page = try await testClient(transport).workflowStates.list(.full)

        #expect(page.items[0].type == .backlog)
        #expect(page.items[0].position == 0)
        #expect(page.items[0].color == "#cccccc")
        #expect(page.items[0].verb == "backlog")
        #expect(page.items[0].numStories == 4)
        #expect(page.items[0].workflow.name == "Standard")
        #expect(page.items[1].type == .unstarted)
        #expect(page.items[1].color == nil)
        #expect(page.items[1].verb == nil)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/list", in: .module))

        _ = try await testClient(transport).workflowStates.list(limit: 5, order: .descending(.position))

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "position", "order_dir": "desc", "fields": slimFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/list", in: .module))

        _ = try await testClient(transport).workflowStates.list(after: "state-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/workflow-states",
            query: ["cursor": "state-cursor-two", "fields": slimFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("workflow-states/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=state-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await state in testClient(transport).workflowStates.all(limit: 2) {
            names.append(state.name)
        }

        #expect(names == ["Backlog", "To Do"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": slimFields])
        expectRequest(transport.requests[1], query: ["cursor": "state-cursor-two", "fields": slimFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/list", in: .module))

        let page = try await testClient(transport).workflowStates.list(WorkflowStateName.self)

        #expect(page.items.map(\.name) == ["Backlog", "To Do"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).workflowStates.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../workflows/{workflow-public-id}/states` takes `limit`, `cursor`, `order_by` (`position`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `WorkflowState`.
    /// Observed: Fixtures/workflow-states/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aWorkflowsStatesAreListedUnderTheWorkflow() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/list", in: .module))

        let page = try await testClient(transport).workflows(Workflow.ID(500_000_327)).states.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/workflows/500000327/states",
            query: ["limit": "2", "fields": slimFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/workflow-states/{workflow-state-public-id}` answers `{"entity": WorkflowState}`.
    /// Observed: Fixtures/workflow-states/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/entity", in: .module))

        let state = try await testClient(transport).workflowStates(WorkflowState.ID(500_000_328)).get(.full)

        #expect(state.name == "Backlog")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/workflow-states/500000328",
            query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).workflowStates(WorkflowState.ID(1)).get()
        }
    }

    // MARK: - Stories in a state

    /// Spec: `GET /api/v4/{workspace-slug}/workflow-states/{workflow-state-public-id}/stories` answers a page of
    /// `Story`, ordered by `updated_at`, `position` or `created_at`.
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStatesStoriesAreListedUnderTheState() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).workflowStates(WorkflowState.ID(500_000_328)).stories.list(limit: 3)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/workflow-states/500000328/stories",
            query: ["limit": "3", "fields": "id,name,app_url,uri"]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a workflow state's name.
@Entity(WorkflowState.Field.self)
private struct WorkflowStateName {
    let id: WorkflowState.ID
    let name: String
}
