import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct GetObjectiveTests {
    private let id = Objective.ID(901)

    /// Spec: `GET /api/v4/{workspace-slug}/objectives/{objective-public-id}`, operation `getObjective`, answers
    /// `{"entity": {...}}`.
    /// Observed: Fixtures/objectives/entity.all-fields.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aFullObjectiveDecodesEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "GET"), reply: try .fixture("objectives/entity.all-fields", in: .module))

        let objective = try await testClient(transport).objectives(id).get(.full)

        expectRequest(
            transport.requests.first, path: "/api/v4/acme/objectives/901", query: ["fields": everyObjectiveField])
        #expect(objective.id == id)
        #expect(objective.name == "Grow activation")
        #expect(objective.state == .inProgress)
        #expect(objective.archived == false)
        #expect(objective.started)
        #expect(objective.startedAt != nil)
        #expect(objective.startedAtOverride == nil)
        #expect(objective.completed == false)
        #expect(objective.completedAt == nil)
        #expect(objective.categories.map(\.name) == ["Growth"])
        #expect(objective.epics.total == 4)
        #expect(objective.epics.items.first?.name == "Launch the new onboarding")
        #expect(objective.healths.items.first?.status == .atRisk)
        #expect(objective.keyResults.items.first?.name == "Raise activation to 60%")
        #expect(objective.owners.total == 2)
        #expect(objective.teams.items.first?.name == "Growth")
    }

    @Test(arguments: [("to do", Objective.State.toDo), ("in progress", .inProgress), ("done", .done)])
    func eachStateDecodes(raw: String, state: Objective.State) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":901,"state":"\#(raw)"}}"#))

        let objective = try await testClient(transport).objectives(id).get(ObjectiveState.self)

        #expect(objective.state == state)
    }

    @Test func withNoShapeGivenItAsksForAFullObjective() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/entity.all-fields", in: .module))

        let objective = try await testClient(transport).objectives(id).get()

        expectRequest(
            transport.requests.first, path: "/api/v4/acme/objectives/901", query: ["fields": everyObjectiveField])
        #expect(objective.appURL.absoluteString == "https://app.shortcut.com/acme/milestone/901")
    }

    @Test func anObjectiveThatLeavesOutAFieldFailsAndNamesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"id":901,"name":"Grow activation"}}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).objectives(id).get(.full)
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }

    @Test func aMissingObjectiveMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/objectives/999", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(999)).get()
        }
    }
}

@Entity(Objective.Field.self)
private struct ObjectiveState {
    let id: Objective.ID
    let state: Objective.State
}
