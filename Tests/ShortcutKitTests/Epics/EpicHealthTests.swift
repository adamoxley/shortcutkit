import Foundation
import ShortcutKit
import Testing

@Suite struct EpicHealthTests {
    private let epic = Epic.ID(101)
    private let slimFields = "id,status,created_at,updated_at"
    private let firstHealth = Epic.Health.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000a01")!)

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths`, status is one of `At Risk`, `On Track`,
    /// `Off Track` and `No Health`. `HealthSlim` requires `created_at`, `entity_type`, `id`, `status` and `updated_at`.
    /// Observed: Fixtures/epics/health.list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response. The fixture's `Paused` status is invented to show that
    /// an unrecognised value decodes to `.unknown`.
    @Test func withNoShapeGivenTheListIsSlimAsTheAPIDefinesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        let page = try await testClient(transport).epics(epic).health.list()

        let status: Epic.Health.Status = page.items[0].status
        let createdAt: Date = page.items[0].createdAt
        #expect(page.items.count == 2)
        #expect(page.total == 3)
        #expect(page.nextCursor == "health-cursor-two")
        #expect(status == .atRisk)
        #expect(createdAt.timeIntervalSince1970 > 0)
        #expect(page.items[1].status == .unknown("Paused"))
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["fields": slimFields]
        )
    }

    @Test func fullHoldsNonOptionalValuesAndLeavesTheFieldsParameterOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        let page = try await testClient(transport).epics(epic).health.list(.full)

        let author: Member.Slim = page.items[0].author
        #expect(author.name == "Ada Example")
        #expect(page.items[0].text == "Waiting on design.")
        #expect(page.items[0].objective?.name == "Grow activation")
        #expect(page.items[0].epic?.name == "Launch the new onboarding")
        #expect(page.items[1].text == nil)
        #expect(page.items[1].objective == nil)
        #expect(page.items[1].epic == nil)
        expectRequest(transport.requests.first, query: [:])
    }

    @Test func fullFailsWhenTheResponseLeavesOutAField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.page(#"{"id":"\#(Self.uuid)","status":"On Track"}"#)))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(epic).health.list(.full)
        }
    }

    @Test func slimFailsWhenTheResponseLeavesOutAField() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                Self.page(#"{"id":"\#(Self.uuid)","status":"On Track","created_at":"2026-11-10T09:30:00Z"}"#)))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(epic).health.list()
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }

    @Test func fieldsAsksForOnlyThoseAndEveryPropertyButIDIsOptional() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.page(#"{"id":"\#(Self.uuid)","text":null}"#)))

        let page = try await testClient(transport).epics(epic).health.list(.fields([.text]))

        #expect(page.items[0].text == nil)
        #expect(page.items[0].status == nil)
        expectRequest(transport.requests.first, query: ["fields": "id,text"])
    }

    @Test func aSelectionFailsWhenARequestedFieldIsMissing() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.page(#"{"id":"\#(Self.uuid)"}"#)))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(epic).health.list(.fields([.status]))
        }
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        let page = try await testClient(transport).epics(epic).health.list(HealthNote.self)

        #expect(page.items.map(\.text) == ["Waiting on design.", nil])
        expectRequest(transport.requests.first, query: ["fields": "id,text"])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics(epic).health.list(limit: 5, order: .descending(.createdAt))

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_by": "created_at", "order_dir": "desc", "fields": slimFields]
        )
    }

    @Test func updatedAtOrderingIsSentAsUpdatedAt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics(epic).health.list(order: .ascending(.updatedAt))

        expectRequest(
            transport.requests.first,
            query: ["order_by": "updated_at", "order_dir": "asc", "fields": slimFields])
    }

    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics(epic).health.list(after: "health-cursor-two")

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["cursor": "health-cursor-two", "fields": slimFields]
        )
    }

    @Test func allWalksEveryPageWithTheShapesFields() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("epics/health.list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=health-cursor-two") == true }),
            reply: .json(
                Self.page(
                    #"{"id":"\#(Self.uuid)","status":"On Track","created_at":"2026-11-10T09:30:00Z","updated_at":"2026-11-10T09:30:00Z"}"#
                )))

        var ids: [UUID] = []
        for try await update in testClient(transport).epics(epic).health.all(limit: 2) {
            ids.append(update.id.rawValue)
        }

        #expect(ids.count == 3)
        #expect(transport.requests.count == 2)
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": slimFields])
        expectRequest(transport.requests[1], query: ["cursor": "health-cursor-two", "fields": slimFields])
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
            _ = try await testClient(transport).epics(epic).health.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths/{epic-health-public-id}` answers with
    /// `{"entity": {...}}`.
    /// Observed: Fixtures/epics/health.created.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneUpdateSendsItsIDInLowerCaseAndDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module))

        let update = try await testClient(transport).epics(epic).health(firstHealth).get(.full)

        #expect(update.status == .onTrack)
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/epic-healths/00000000-0000-4000-8000-000000000a01",
            query: [:]
        )
    }

    @Test func gettingOneUpdateWithNoShapeIsSlim() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module))

        let update = try await testClient(transport).epics(epic).health(firstHealth).get()

        #expect(update.status == .onTrack)
        expectRequest(transport.requests.first, query: ["fields": slimFields])
    }

    @Test func aMissingUpdateMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).epics(epic).health(firstHealth).get()
        }
    }

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths` takes `status` (required) and `text`,
    /// and answers 201 with `{"entity": {...}}`.
    /// Observed: Fixtures/epics/health.created.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func creatingAnUpdateSendsTheBodyAndReturnsItSlim() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module, status: 201))

        let update = try await testClient(transport).epics(epic).health.create(
            .init(status: .onTrack, text: "Back on schedule."))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["fields": slimFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"status":"On Track","text":"Back on schedule."}"#
        )
        #expect(update.id.rawValue == UUID(uuidString: "00000000-0000-4000-8000-000000000a03"))
        #expect(update.status == .onTrack)
    }

    @Test func aCreatedUpdateCanComeBackInAnotherShape() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module, status: 201))

        let update = try await testClient(transport).epics(epic).health.create(
            .init(status: .onTrack, text: "Back."), .full)

        #expect(update.text == "Back on schedule.")
        #expect(update.author.name == "Ada Example")
        expectRequest(transport.requests.first, query: [:])
    }

    @Test func anUpdateWithNoTextLeavesTheTextKeyOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module, status: 201))

        _ = try await testClient(transport).epics(epic).health.create(.init(status: .atRisk))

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

        _ = try await testClient(transport).epics(epic).health.create(.init(status: status))

        expectRequest(transport.requests.first, json: #"{"status":"\#(raw)"}"#)
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.notFound(.init(status: 404, message: nil))) {
            _ = try await testClient(transport).epics(Epic.ID(999)).health.create(.init(status: .onTrack))
        }
    }

    // MARK: - Helpers

    private static let uuid = "00000000-0000-4000-8000-000000000a01"

    private static func page(_ item: String) -> String {
        #"{"current_items":1,"total_items":1,"entities":[\#(item)]}"#
    }
}

private struct HealthNote: FieldsModel {
    static var fields: Fields<Epic.Health.Field> { [.text] }

    let id: Epic.Health.ID
    let text: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Health.Field.self)

        id = try container.decode(Epic.Health.ID.self, forKey: .id)
        text = try container.decodeIfPresent(String.self, forKey: .text)
    }
}
