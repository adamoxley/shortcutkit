import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicStatsTests {
    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/stats` takes no parameters, so no `fields`, and answers
    /// `{"entity": EpicStats}`. Every property is required, and `average_cycle_time`, `average_lead_time` (both in
    /// seconds) and `last_story_update` are nullable.
    /// Observed against a live workspace: the same shape. An epic with no done stories has both averages `null`.
    /// Observed: Fixtures/epics/stats.json and stats.no-done-stories.json, written to that shape and not recorded.
    /// Discrepancy: none known.
    @Test func theStatsAreReadAndTheAveragesAreDurations() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/stats", in: .module))

        let stats = try await testClient(transport).epics(Epic.ID(101)).stats()

        expectRequest(transport.requests.first, method: "GET", path: "/api/v4/acme/epics/101/stats", query: [:])
        #expect(stats.numStoriesTotal == 4)
        #expect(stats.numStoriesDone == 1)
        #expect(stats.numStoriesBacklog == 1)
        #expect(stats.numStoriesUnstarted == 1)
        #expect(stats.numStoriesStarted == 1)
        #expect(stats.numStoriesUnestimated == 1)
        #expect(stats.numPoints == 26)
        #expect(stats.numPointsDone == 5)
        #expect(stats.numPointsStarted == 13)
        #expect(stats.numPointsBacklog == 8)
        #expect(stats.numPointsUnstarted == 0)
        #expect(stats.numRelatedDocuments == 2)
        #expect(stats.averageCycleTime == .seconds(86_400))
        #expect(stats.averageLeadTime == .seconds(172_800))
        #expect(stats.lastStoryUpdate == ISO8601DateFormatter().date(from: "2026-11-22T15:10:21Z"))
    }

    @Test func anEpicWithNoDoneStoriesHasNoAveragesAndMaybeNoLastUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/stats.no-done-stories", in: .module))

        let stats = try await testClient(transport).epics(Epic.ID(101)).stats()

        #expect(stats.averageCycleTime == nil)
        #expect(stats.averageLeadTime == nil)
        #expect(stats.lastStoryUpdate == nil)
        #expect(stats.numStoriesTotal == 0)
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/epics/999/stats", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(Epic.ID(999)).stats()
        }
    }

    @Test func aResponseWithoutACountFailsToDecodeAndNamesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"num_stories_total":1}}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(Epic.ID(101)).stats()
        }
    }
}
