import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicHealthTests {
    private let epic = Epic.ID(101)
    private let firstHealth = Epic.Health.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000a01")!)

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths`, status is one of `At Risk`, `On Track`,
    /// `Off Track` and `No Health`. `HealthSlim` requires `created_at`, `entity_type`, `id`, `status` and `updated_at`.
    /// Observed: Fixtures/epics/health.list.json, written from the spec shape and not recorded.
    /// Discrepancy: none. Validated against the live API. The fixture's `Paused` status is invented to show that
    /// an unrecognised value decodes to `.unknown`.
    @Test func withNoShapeGivenTheListIsFullAsTheAPIDefinesIt() async throws {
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
            query: ["fields": everyEpicHealthField]
        )
    }

    @Test func fullHoldsNonOptionalValuesAndAsksForEveryField() async throws {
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
        expectRequest(
            transport.requests.first, query: ["fields": "id,status,text,author,objective,epic,created_at,updated_at"])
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
            query: ["limit": "5", "order_by": "created_at", "order_dir": "desc", "fields": everyEpicHealthField]
        )
    }

    @Test func updatedAtOrderingIsSentAsUpdatedAt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics(epic).health.list(order: .ascending(.updatedAt))

        expectRequest(
            transport.requests.first,
            query: ["order_by": "updated_at", "order_dir": "asc", "fields": everyEpicHealthField])
    }

    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.list", in: .module))

        _ = try await testClient(transport).epics(epic).health.list(after: "health-cursor-two")

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["cursor": "health-cursor-two", "fields": everyEpicHealthField]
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
                    Self.completeHealth
                )))

        var ids: [UUID] = []
        for try await update in testClient(transport).epics(epic).health.all(limit: 2) {
            ids.append(update.id.rawValue)
        }

        #expect(ids.count == 3)
        #expect(transport.requests.count == 2)
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": everyEpicHealthField])
        expectRequest(transport.requests[1], query: ["cursor": "health-cursor-two", "fields": everyEpicHealthField])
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
    /// Discrepancy: none. Validated against the live API.
    @Test func gettingOneUpdateSendsItsIDInLowerCaseAndDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module))

        let update = try await testClient(transport).epics(epic).health(firstHealth).get(.full)

        #expect(update.status == .onTrack)
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/epics/101/epic-healths/00000000-0000-4000-8000-000000000a01",
            query: ["fields": "id,status,text,author,objective,epic,created_at,updated_at"]
        )
    }

    @Test func gettingOneUpdateWithNoShapeIsFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module))

        let update = try await testClient(transport).epics(epic).health(firstHealth).get()

        #expect(update.status == .onTrack)
        expectRequest(transport.requests.first, query: ["fields": everyEpicHealthField])
    }

    @Test func aMissingUpdateMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/epics/101/epic-healths/00000000-0000-4000-8000-000000000a01",
                    status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(epic).health(firstHealth).get()
        }
    }

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths` takes `status` (required) and `text`,
    /// and answers 201 with `{"entity": {...}}`.
    /// Observed: Fixtures/epics/health.created.json, written from the spec shape and not recorded.
    /// Discrepancy: none. Validated against the live API.
    @Test func creatingAnUpdateSendsTheBodyAndReturnsItFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module, status: 201))

        let update = try await testClient(transport).epics(epic).health.create(
            .init(status: .onTrack, text: "Back on schedule."))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/epics/101/epic-healths",
            query: ["fields": everyEpicHealthField],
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
        expectRequest(
            transport.requests.first, query: ["fields": "id,status,text,author,objective,epic,created_at,updated_at"])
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

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/epics/{epic-public-id}/epic-healths/{epic-health-public-id}` takes `status`
    /// and `text`, answers 200 with `{"entity": {...}}`, and only the author of the update can change it.
    @Test func updatingAnUpdateSendsOnlyWhatIsSetAndReturnsItFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module))

        let update = try await testClient(transport).epics(epic).health(firstHealth).update(
            with: .init(status: .set(.atRisk)))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/epics/101/epic-healths/00000000-0000-4000-8000-000000000a01",
            query: ["fields": everyEpicHealthField],
            headers: ["Content-Type": "application/json"],
            json: #"{"status":"At Risk"}"#
        )
        #expect(update.status == .onTrack)
    }

    @Test func updatingTheTextAloneSendsOnlyTheText() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/health.created", in: .module))

        _ = try await testClient(transport).epics(epic).health(firstHealth).update(with: .init(text: .set("Back.")))

        expectRequest(transport.requests.first, json: #"{"text":"Back."}"#)
    }

    @Test func updatingSomeoneElsesUpdateMapsToForbidden() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Only the author can update"}"#, status: 403))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(epic).health(firstHealth).update(with: .init(text: .set("x")))
        }
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "POST", path: "/api/v4/acme/epics/999/epic-healths", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(Epic.ID(999)).health.create(.init(status: .onTrack))
        }
    }

    // MARK: - Helpers

    private static let uuid = "00000000-0000-4000-8000-000000000a01"

    private static let author =
        #"{"id":"00000000-0000-4000-8000-000000000001","name":"Ada Example","uri":"https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-000000000001"}"#

    /// A health update with every field the full model reads.
    private static var completeHealth: String {
        #"{"id":"\#(uuid)","status":"On Track","text":null,"author":\#(author),"objective":null,"epic":null,"#
            + #""created_at":"2026-11-10T09:30:00Z","updated_at":"2026-11-10T09:30:00Z"}"#
    }

    private static func page(_ item: String) -> String {
        #"{"current_items":1,"total_items":1,"entities":[\#(item)]}"#
    }
}

private struct HealthNote: FieldsModel {
    static var fields: Fields<Epic.Health.Field> { Fields(Epic.Health.Field.text) }

    let id: Epic.Health.ID
    let text: String?

    init(from decoder: any Decoder) throws {
        let container = try FieldContainer<Epic.Health.Field>(decoder)

        id = try container.decode(Epic.Health.Field.id)
        text = try container.decode(Epic.Health.Field.text)
    }
}
