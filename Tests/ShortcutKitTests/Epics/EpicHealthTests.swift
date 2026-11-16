import Foundation
import ShortcutKit
import Testing

@Suite struct EpicHealthTests {
    private let fields = "id,status,text"

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths`, status is one of `At Risk`, `On Track`,
    /// `Off Track` and `No Health`.
    /// Observed: Fixtures/epics/health.list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response. The fixture's `Paused` status is invented to show that
    /// an unrecognised value decodes to `.unknown`.
    @Test func updatesDecodeAndAnUnrecognisedStatusIsUnknown() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        let page = try await testClient(transport).epics.healthUpdates(of: Epic.ID(101))

        #expect(page.items.count == 2)
        #expect(page.total == 3)
        #expect(page.nextCursor == "health-cursor-two")
        #expect(page.items[0].status == .atRisk)
        #expect(page.items[0].text == "Waiting on design.")
        #expect(page.items[0].author?.name == "Ada Example")
        #expect(page.items[1].status == .unknown("Paused"))
        #expect(page.items[1].text == nil)
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics.healthUpdates(
            of: Epic.ID(101), limit: 5, order: .descending(.createdAt))

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["limit": "5", "order_by": "created_at", "order_dir": "desc", "fields": fields]
        )
    }

    @Test func updatedAtOrderingIsSentAsUpdatedAt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics.healthUpdates(of: Epic.ID(101), order: .ascending(.updatedAt))

        expectRequest(
            transport.requests.first, query: ["order_by": "updated_at", "order_dir": "asc", "fields": fields])
    }

    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics.healthUpdates(of: Epic.ID(101), after: "health-cursor-two")

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["cursor": "health-cursor-two", "fields": fields]
        )
    }

    /// Spec: `POST /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths` takes `status` (required) and `text`,
    /// and answers 201 with `{"entity": {...}}`.
    /// Observed: Fixtures/epics/health.created.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func addingAnUpdateSendsTheBodyAndDecodesTheResponse() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module, status: 201))

        let update = try await testClient(transport).epics.addHealthUpdate(
            to: Epic.ID(101), status: .onTrack, text: "Back on schedule.")

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["fields": fields],
            headers: ["Content-Type": "application/json"],
            json: #"{"status":"On Track","text":"Back on schedule."}"#
        )
        #expect(update.id.rawValue == UUID(uuidString: "00000000-0000-4000-8000-000000000a03"))
        #expect(update.status == .onTrack)
        #expect(update.text == "Back on schedule.")
    }

    @Test func anUpdateWithNoTextLeavesTheTextKeyOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module, status: 201))

        _ = try await testClient(transport).epics.addHealthUpdate(to: Epic.ID(101), status: .atRisk)

        expectRequest(transport.requests.first, json: #"{"status":"At Risk"}"#)
    }

    @Test(arguments: [
        (Epic.Health.Status.atRisk, "At Risk"),
        (.onTrack, "On Track"),
        (.offTrack, "Off Track"),
        (.noHealth, "No Health"),
        (.unknown("Paused"), "Paused"),
    ])
    func eachStatusIsSentAsItsExactString(status: Epic.Health.Status, raw: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module, status: 201))

        _ = try await testClient(transport).epics.addHealthUpdate(to: Epic.ID(101), status: status)

        expectRequest(transport.requests.first, json: #"{"status":"\#(raw)"}"#)
    }

    @Test(arguments: [0, -1, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                response: nil
            )
        ) {
            _ = try await testClient(transport).epics.healthUpdates(of: Epic.ID(101), limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).epics.addHealthUpdate(to: Epic.ID(999), status: .onTrack)
        }
    }
}
