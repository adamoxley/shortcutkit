import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CreateEpicTests {
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)
    private let date = ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z")!

    /// Spec: `POST /api/v4/{workspace-slug}/epics` requires `name` (1 to 256 characters) and takes
    /// `completed_at_override`, `deadline`, `description`, `epic_state_id`, `external_id`, `follower_ids`,
    /// `objective_ids`, `owner_ids`, `planned_start_date`, `requested_by_id`, `started_at_override` and `team_ids`. It
    /// answers 201 with `{"entity": {...}}`.
    /// Observed: Fixtures/epics/get.ok.json is used as the response, written from the spec shape and not recorded.
    /// Discrepancy: none. Validated against the live API.
    @Test func aCreateSendsOnlyTheNameAndDecodesTheEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module, status: 201))

        let epic = try await testClient(transport).epics.create(.init(name: "Launch the new onboarding"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/epics",
            query: ["fields": everyEpicField],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Launch the new onboarding"}"#
        )
        #expect(epic.id.rawValue == 101)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module, status: 201))

        _ = try await testClient(transport).epics.create(
            .init(
                name: "Launch", completedAtOverride: date, deadline: date, description: "Onboarding.",
                epicStateID: Epic.State.ID(7), externalID: "ext-1", followerIDs: [member],
                objectiveIDs: [Objective.ID(3001)], ownerIDs: [member], plannedStartDate: date,
                requestedByID: member, startedAtOverride: date, teamIDs: [team]),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": everyEpicField],
            json: """
                {"completed_at_override":"2026-12-01T00:00:00Z","deadline":"2026-12-01T00:00:00Z",\
                "description":"Onboarding.","epic_state_id":7,"external_id":"ext-1",\
                "follower_ids":["00000000-0000-4000-8000-000000000001"],"name":"Launch",\
                "objective_ids":[3001],"owner_ids":["00000000-0000-4000-8000-000000000001"],\
                "planned_start_date":"2026-12-01T00:00:00Z",\
                "requested_by_id":"00000000-0000-4000-8000-000000000001",\
                "started_at_override":"2026-12-01T00:00:00Z",\
                "team_ids":["00000000-0000-4000-8000-000000000b01"]}
                """
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 256 characters"),
                    .init(name: "description", reason: "must be at most 100,000 characters"),
                    .init(name: "external_id", reason: "must be at most 128 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).epics.create(
                .init(
                    name: "", description: String(repeating: "a", count: 100_001),
                    externalID: String(repeating: "b", count: 129)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: "/api/v4/acme/epics", status: 422, message: nil))
        ) {
            _ = try await testClient(transport).epics.create(.init(name: "Launch"))
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/epics/{epic-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: the API answers 422 to a delete of an epic that isn't archived unless `force` is sent. The spec says
    /// `force` overrides the check, and the SDK sends it when asked.
    @Test func deletingAnEpicSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).epics(Epic.ID(101)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/epics/101", query: [:])
    }

    /// Observed against a live workspace: deleting an epic that isn't archived answers 422 "Cannot delete a non-archived
    /// Epic", and `force=true` deletes it.
    @Test func forcingAsksTheAPIToDeleteAnUnarchivedEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).epics(Epic.ID(101)).delete(force: true)

        expectRequest(
            transport.requests.first, method: "DELETE", path: "/api/v4/acme/epics/101", query: ["force": "true"])
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/epics/999", status: 404, message: nil))
        ) {
            try await testClient(transport).epics(Epic.ID(999)).delete()
        }
    }
}
