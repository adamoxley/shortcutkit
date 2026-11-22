import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateIterationTests {
    private let id = Iteration.ID(701)
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let otherMember = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000002")!)

    /// Spec: `PATCH /api/v4/{workspace-slug}/iterations/{iteration-public-id}` takes `description`, `end_date`,
    /// `name`, `start_date`, and `follower_ids` and `team_ids` each with `_add` and `_remove`, and answers
    /// `{"entity": {...}}`.
    /// Observed: Fixtures/iterations/entity.all-fields.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFieldsAndDecodesTheIteration() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/entity.all-fields", in: .module))

        let iteration = try await testClient(transport).iterations(id).update(with: .init(name: .set("Renamed")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/iterations/701",
            query: ["fields": everyIterationField],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Renamed"}"#
        )
        #expect(iteration.id == id)
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/entity.all-fields", in: .module))

        _ = try await testClient(transport).iterations(id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func everyFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/entity.all-fields", in: .module))

        _ = try await testClient(transport).iterations(id).update(
            with: .init(
                description: .set("Onboarding."), endDate: .set(.init(year: 2026, month: 11, day: 20)),
                name: .set("Renamed"), startDate: .set(.init(year: 2026, month: 11, day: 5)),
                followerIDs: .init(replacement: [member], additions: [otherMember], removals: [member]),
                teamIDs: .init(additions: [Team.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000000a1")!)])),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": everyIterationField],
            json: """
                {"description":"Onboarding.","end_date":"2026-11-20",\
                "follower_ids":["00000000-0000-4000-8000-000000000001"],\
                "follower_ids_add":["00000000-0000-4000-8000-000000000002"],\
                "follower_ids_remove":["00000000-0000-4000-8000-000000000001"],"name":"Renamed",\
                "start_date":"2026-11-05","team_ids_add":["00000000-0000-4000-8000-0000000000a1"]}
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
            _ = try await testClient(transport).iterations(id).update(
                with: .init(description: .set(String(repeating: "a", count: 100_001)), name: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingIterationMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "PATCH", path: "/api/v4/acme/iterations/999", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).iterations(Iteration.ID(999)).update(with: .init(name: .set("x")))
        }
    }
}
