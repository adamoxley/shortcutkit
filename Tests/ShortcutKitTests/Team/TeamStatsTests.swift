import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct TeamStatsTests {
    private let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000000AA")!)

    /// Spec: `GET /api/v4/{workspace-slug}/teams/{team-public-id}/stats` takes no `fields` and answers
    /// `{"entity": TeamStats}`, every property required.
    /// Observed: Fixtures/teams/stats.json is a live response from the sandbox. The id may be upper case.
    @Test func theStatsAreReadAndTheIDIsLowerCase() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/stats", in: .module))

        let stats = try await testClient(transport).teams(team).stats()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/teams/00000000-0000-4000-8000-0000000000aa/stats",
            query: [:])
        #expect(stats.numStories == 20)
        #expect(stats.numStoriesBacklog == 2)
        #expect(stats.numStoriesStarted == 4)
        #expect(stats.numEpicsStarted == 3)
    }

    @Test func aMissingTeamMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Resource not found."}"#, status: 404))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).teams(team).stats()
        }
    }
}
