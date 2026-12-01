import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CreateIterationTests {
    private let start = CalendarDay(year: 2026, month: 11, day: 2)
    private let end = CalendarDay(year: 2026, month: 11, day: 15)
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000000a1")!)

    /// Spec: `POST /api/v4/{workspace-slug}/iterations` requires `name`, `start_date` and `end_date`, takes
    /// `description`, `follower_ids` and `team_ids`, and answers `201` with `{"entity": {...}}`.
    /// Observed: Fixtures/iterations/entity.all-fields.json is used as the response, not recorded.
    /// Discrepancy: the spec says the dates are date-times, but the API takes plain dates only (`yyyy-MM-dd`) and answers 422 to a
    /// timestamp. The SDK sends plain dates.
    @Test func aCreateSendsTheRequiredFieldsAndDecodesTheIteration() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/entity.all-fields", in: .module, status: 201))

        let iteration = try await testClient(transport).iterations.create(
            .init(name: "Sprint 12", startDate: start, endDate: end))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/iterations",
            query: ["fields": everyIterationField],
            headers: ["Content-Type": "application/json"],
            json: #"{"end_date":"2026-11-15","name":"Sprint 12","start_date":"2026-11-02"}"#
        )
        #expect(iteration.id.rawValue == 701)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/entity.all-fields", in: .module, status: 201))

        _ = try await testClient(transport).iterations.create(
            .init(
                name: "Sprint 12", startDate: start, endDate: end, description: "Onboarding.",
                followerIDs: [member], teamIDs: [team]),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": everyIterationField],
            json: """
                {"description":"Onboarding.","end_date":"2026-11-15",\
                "follower_ids":["00000000-0000-4000-8000-000000000001"],"name":"Sprint 12",\
                "start_date":"2026-11-02","team_ids":["00000000-0000-4000-8000-0000000000a1"]}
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
            _ = try await testClient(transport).iterations.create(
                .init(name: "", startDate: start, endDate: end, description: String(repeating: "a", count: 100_001)))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func theAPIRejectingAnIterationMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: "/api/v4/acme/iterations", status: 422, message: nil)
            )
        ) {
            _ = try await testClient(transport).iterations.create(.init(name: "x", startDate: end, endDate: start))
        }
    }
}
