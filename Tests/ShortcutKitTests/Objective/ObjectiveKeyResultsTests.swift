import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ObjectiveKeyResultsTests {
    private let fullFields =
        "id,name,type,progress,objective,initial_observed_value,current_observed_value,current_target_value,"
        + "created_at,updated_at,uri"

    /// Spec: `GET /api/v4/{workspace-slug}/objectives/{objective-public-id}/key-results` takes `limit`, `cursor`,
    /// `order_by` (`updated_at`), `order_dir`, `filter` (`all`, the only value) and `fields`, and answers a page of
    /// `KeyResult`.
    /// Observed: Fixtures/objectives/key-results.first-page.json, written from the spec shape and not recorded. The
    /// free plan has no key results, so a live workspace answers an empty page (`entities: []`, `total_items: 0`).
    /// Discrepancy: the shape is not checked against a live response with key results in it. Check it on the paid
    /// workspace.
    @Test func anObjectivesKeyResultsAreFullAndListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/key-results.first-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).keyResults.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/objectives/901/key-results",
            query: ["fields": fullFields]
        )
        #expect(page.items.map(\.name) == ["Test coverage", "Signups"])
        #expect(page.items.map(\.progress) == [62, 58])
        #expect(page.items[0].type == .percent)
        #expect(page.items[1].type == .numeric)
        #expect(page.items[0].objective.name == "Ship the SDK")
        #expect(page.nextCursor == "kr-cursor-two")
        #expect(page.total == 3)

        guard case .percent(let measurement) = page.items[0].measure else {
            Issue.record("Expected a percent measure")
            return
        }

        #expect(measurement.current.value == Decimal(string: "72.5"))
        #expect(measurement.target.value == 80)
    }

    @Test func anEmptyPageIsFine() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"current_items":0,"current_page":1,"total_items":0,"total_pages":0,"entities":[]}"#))

        let page = try await testClient(transport).objectives(Objective.ID(901)).keyResults.list()

        #expect(page.items.isEmpty)
        #expect(page.nextCursor == nil)
        #expect(page.total == 0)
    }

    @Test func orderAndLimitAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/key-results.last-page", in: .module))

        _ = try await testClient(transport).objectives(Objective.ID(901)).keyResults.list(
            limit: 5, order: .descending(.updatedAt))

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_by": "updated_at", "order_dir": "desc", "fields": fullFields]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/key-results.last-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).keyResults.list(after: "kr-cursor-two")

        expectRequest(transport.requests.first, query: ["cursor": "kr-cursor-two", "fields": fullFields])
        #expect(page.items.map(\.name) == ["Crash-free sessions"])
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("objectives/key-results.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=kr-cursor-two") == true }),
            reply: try .fixture("objectives/key-results.last-page", in: .module))

        var names: [String] = []
        for try await keyResult in testClient(transport).objectives(Objective.ID(901)).keyResults.all(limit: 2) {
            names.append(keyResult.name)
        }

        #expect(names == ["Test coverage", "Signups", "Crash-free sessions"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "kr-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/key-results.last-page", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(901)).keyResults.list(
            ObjectiveKeyResultName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(page.items.map(\.name) == ["Crash-free sessions"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(901)).keyResults.list(limit: 101)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingObjectiveMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/objectives/999/key-results", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(999)).keyResults.list()
        }
    }
}

/// A model of the tests' own: just a key result's name.
@Entity(KeyResult.Field.self)
private struct ObjectiveKeyResultName {
    let id: KeyResult.ID
    let name: String
}
