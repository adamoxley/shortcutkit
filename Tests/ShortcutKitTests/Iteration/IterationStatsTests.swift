import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct IterationStatsTests {
    /// Spec: `GET /api/v4/{workspace-slug}/iterations/{iteration-public-id}/stats` takes no `fields` and answers
    /// `{"entity": IterationStats}`, every property required.
    /// Observed: Fixtures/iterations/stats.json is a live response from the sandbox, and an unknown iteration answers 404.
    @Test func theStatsAreRead() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/stats", in: .module))

        let stats = try await testClient(transport).iterations(Iteration.ID(75)).stats()

        expectRequest(transport.requests.first, method: "GET", path: "/api/v4/acme/iterations/75/stats", query: [:])
        #expect(stats.numPoints == 20)
        #expect(stats.numPointsDone == 5)
        #expect(stats.numStoriesStarted == 3)
        #expect(stats.numStoriesUnestimated == 3)
        #expect(stats.numRelatedDocuments == 0)
    }

    @Test func aMissingIterationMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Resource not found."}"#, status: 404))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).iterations(Iteration.ID(999)).stats()
        }
    }
}
