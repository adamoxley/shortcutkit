import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct WorkflowStateStatsTests {
    private let state = WorkflowState.ID(500_000_328)

    /// Spec: `GET /api/v4/{workspace-slug}/workflow-states/{workflow-state-public-id}/stats` takes no `fields` and
    /// answers `{"entity": WorkflowStateStats}`, with both counts required.
    @Test func theStatsAreRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("workflow-states/stats", in: .module))

        let stats = try await testClient(transport).workflowStates(state).stats()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/workflow-states/500000328/stats", query: [:])
        #expect(stats.numStories == 4)
        #expect(stats.numStoryTemplates == 102)
    }

    @Test func aMissingWorkflowStateMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Resource not found."}"#, status: 404))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).workflowStates(state).stats()
        }

        guard case .notFound? = error else {
            Issue.record("Expected a notFound error, got \(String(describing: error))")
            return
        }
    }
}
