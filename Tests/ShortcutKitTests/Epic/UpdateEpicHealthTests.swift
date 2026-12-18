import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateEpicHealthTests {
    private let epic = Epic.ID(101)
    private let firstHealth = Epic.Health.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000a01")!)
    private let everyEpicHealthField = "id,status,text,author,objective,epic,created_at,updated_at"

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

    /// Observed: a live `PATCH` of another member's update answers 422 with this message, not 403.
    @Test func updatingSomeoneElsesUpdateMapsToValidationWithNoFields() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"message":"Health status can only be modified by original author"}"#, status: 422))

        do {
            _ = try await testClient(transport).epics(epic).health(firstHealth).update(with: .init(text: .set("x")))
            Issue.record("Expected a throw")
        } catch ShortcutError.validation(let fields, let response) {
            #expect(fields == nil)
            #expect(response?.status == 422)
        }
    }
}
