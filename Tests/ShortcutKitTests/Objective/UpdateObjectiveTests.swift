import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateObjectiveTests {
    private let id = Objective.ID(901)
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let date = ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z")!

    /// Spec: `PATCH /api/v4/{workspace-slug}/objectives/{objective-public-id}` takes `archived`,
    /// `completed_at_override`, `description`, `name`, `started_at_override`, `state`, and `category_ids`,
    /// `owner_ids` and `team_ids` each with `_add` and `_remove`, and answers `{"entity": {...}}`.
    /// Observed: Fixtures/objectives/entity.all-fields.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFieldsAndDecodesTheObjective() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/entity.all-fields", in: .module))

        let objective = try await testClient(transport).objectives(id).update(with: .init(state: .set(.done)))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/objectives/901",
            query: ["fields": everyObjectiveField],
            headers: ["Content-Type": "application/json"],
            json: #"{"state":"done"}"#
        )
        #expect(objective.id == id)
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/entity.all-fields", in: .module))

        _ = try await testClient(transport).objectives(id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func clearingAnOverrideSendsNull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/entity.all-fields", in: .module))

        _ = try await testClient(transport).objectives(id).update(
            with: .init(completedAtOverride: .clear, startedAtOverride: .clear))

        expectRequest(transport.requests.first, json: #"{"completed_at_override":null,"started_at_override":null}"#)
    }

    @Test func everyFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/entity.all-fields", in: .module))

        _ = try await testClient(transport).objectives(id).update(
            with: .init(
                archived: .set(true), completedAtOverride: .set(date), description: .set("Onboarding."),
                name: .set("Renamed"), startedAtOverride: .set(date), state: .set(.inProgress),
                categoryIDs: .init(replacement: [Category.ID(31)], additions: [Category.ID(32)]),
                ownerIDs: .init(removals: [member]),
                teamIDs: .init(additions: [Team.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000000a1")!)])),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": everyObjectiveField],
            json: """
                {"archived":true,"category_ids":[31],"category_ids_add":[32],\
                "completed_at_override":"2026-12-01T00:00:00Z","description":"Onboarding.","name":"Renamed",\
                "owner_ids_remove":["00000000-0000-4000-8000-000000000001"],\
                "started_at_override":"2026-12-01T00:00:00Z","state":"in progress",\
                "team_ids_add":["00000000-0000-4000-8000-0000000000a1"]}
                """
        )
    }

    @Test func aNameOrDescriptionOutsideTheLimitsThrowsBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 256 characters"),
                    .init(name: "description", reason: "must be at most 100,000 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).objectives(id).update(
                with: .init(description: .set(String(repeating: "a", count: 100_001)), name: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingObjectiveMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "PATCH", path: "/api/v4/acme/objectives/999", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).objectives(Objective.ID(999)).update(with: .init(name: .set("x")))
        }
    }
}
