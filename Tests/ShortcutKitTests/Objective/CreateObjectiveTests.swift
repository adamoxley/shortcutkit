import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CreateObjectiveTests {
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000000a1")!)
    private let date = ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z")!

    /// Spec: `POST /api/v4/{workspace-slug}/objectives` requires `name`, takes `category_ids`,
    /// `completed_at_override`, `description`, `owner_ids`, `started_at_override`, `state` and `team_ids`, and answers
    /// `201` with `{"entity": {...}}`.
    /// Observed: Fixtures/objectives/entity.all-fields.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsTheNameAndDecodesTheObjective() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/entity.all-fields", in: .module, status: 201))

        let objective = try await testClient(transport).objectives.create(.init(name: "Grow activation"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/objectives",
            query: ["fields": everyObjectiveField],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Grow activation"}"#
        )
        #expect(objective.id.rawValue == 901)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/entity.all-fields", in: .module, status: 201))

        _ = try await testClient(transport).objectives.create(
            .init(
                name: "Grow activation", categoryIDs: [Category.ID(31)], completedAtOverride: date,
                description: "Onboarding.", ownerIDs: [member], startedAtOverride: date, state: .toDo,
                teamIDs: [team]),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": everyObjectiveField],
            json: """
                {"category_ids":[31],"completed_at_override":"2026-12-01T00:00:00Z","description":"Onboarding.",\
                "name":"Grow activation","owner_ids":["00000000-0000-4000-8000-000000000001"],\
                "started_at_override":"2026-12-01T00:00:00Z","state":"to do",\
                "team_ids":["00000000-0000-4000-8000-0000000000a1"]}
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
            _ = try await testClient(transport).objectives.create(
                .init(name: "", description: String(repeating: "a", count: 100_001)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func theAPIRejectingAnObjectiveMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: "/api/v4/acme/objectives", status: 422, message: nil)
            )
        ) {
            _ = try await testClient(transport).objectives.create(.init(name: "x"))
        }
    }
}
