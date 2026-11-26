import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryIterationsTests {
    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/iterations` takes `limit`, `cursor`, `order_by`
    /// (`updated_at`, `start_date`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `Iteration`.
    /// Observed: Fixtures/stories/iterations.list.json, recorded from the sandbox. It holds the same iteration as the
    /// story's own `iterations` field. `order_by=name` is 400, and a story with no iterations answers an empty page.
    /// Discrepancy: none.
    @Test func aStorysIterationsAreFullIterationsListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/iterations.list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).iterations.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories/701/iterations",
            query: ["fields": everyIterationField]
        )
        #expect(page.items.map(\.name) == ["SDK Sandbox Iteration 1 (past)"])
        #expect(page.items.map(\.startDate) == ["2026-09-01"])
        #expect(page.nextCursor == nil)
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/iterations.list", in: .module))

        _ = try await testClient(transport).stories(Story.ID(701)).iterations.list(
            limit: 5, order: .descending(.startDate), filter: .all)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "start_date", "order_dir": "desc", "filter": "all",
                "fields": everyIterationField,
            ]
        )
    }

    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/iterations.list", in: .module))

        _ = try await testClient(transport).stories(Story.ID(701)).iterations.list(after: "iterations-two")

        expectRequest(transport.requests.first, query: ["cursor": "iterations-two", "fields": everyIterationField])
    }

    @Test func allReadsTheIterationsSendingTheOptionsOnce() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/iterations.list", in: .module))

        var names: [String] = []
        for try await iteration in testClient(transport).stories(Story.ID(701)).iterations.all(limit: 2) {
            names.append(iteration.name)
        }

        #expect(names == ["SDK Sandbox Iteration 1 (past)"])
        expectRequest(transport.requests.first, query: ["limit": "2", "fields": everyIterationField])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/iterations.list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).iterations.list(IterationName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["SDK Sandbox Iteration 1 (past)"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(Story.ID(701)).iterations.list(limit: 101)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories/999/iterations", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).iterations.list()
        }
    }
}

/// A model of the tests' own: just an iteration's name.
@Entity(Iteration.Field.self)
private struct IterationName {
    let id: Iteration.ID
    let name: String
}
