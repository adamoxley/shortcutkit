import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateEpicTests {
    private let fields = everyEpicField
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let otherMember = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000002")!)
    private let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)
    private let date = ISO8601DateFormatter().date(from: "2026-11-20T00:00:00Z")!

    /// Spec: `PATCH /api/v4/{workspace-slug}/epics/{epic-public-id}` takes 22 optional fields and no others, and
    /// answers `{"entity": {...}}`.
    /// Observed: Fixtures/epics/get.ok.json is used as the response, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFieldsAndDecodesTheEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        let epic = try await testClient(transport).epics(Epic.ID(101)).update(with: .init(name: .set("Renamed")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/epics/101",
            query: ["fields": fields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Renamed"}"#
        )
        #expect(epic.id.rawValue == 101)
        #expect(epic.name == "Launch the new onboarding")
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func clearingANullableFieldSendsNull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).update(
            with: .init(
                completedAtOverride: .clear, deadline: .clear, plannedStartDate: .clear, startedAtOverride: .clear)
        )

        expectRequest(
            transport.requests.first,
            json:
                #"{"completed_at_override":null,"deadline":null,"planned_start_date":null,"started_at_override":null}"#
        )
    }

    @Test func aDateIsSentAsISO8601() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).update(with: .init(deadline: .set(date)))

        expectRequest(transport.requests.first, json: #"{"deadline":"2026-11-20T00:00:00Z"}"#)
    }

    @Test func aListCanBeReplacedAddedToAndRemovedFromIndependently() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).update(
            with: .init(
                followerIDs: .replace(with: [member]),
                ownerIDs: .add([otherMember]),
                teamIDs: .remove([team])
            )
        )

        expectRequest(
            transport.requests.first,
            json: """
                {"follower_ids":["00000000-0000-4000-8000-000000000001"],
                 "owner_ids_add":["00000000-0000-4000-8000-000000000002"],
                 "team_ids_remove":["00000000-0000-4000-8000-000000000b01"]}
                """
        )
    }

    /// Every one of the spec's 22 fields has a typed representation, and nothing outside that list can be written.
    @Test func everySpecFieldCanBeSentAndNothingElse() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))
        let everything = CollectionMutation(replacement: [member], additions: [member], removals: [member])

        _ = try await testClient(transport).epics(Epic.ID(101)).update(
            with: .init(
                archived: .set(true),
                completedAtOverride: .set(date),
                deadline: .set(date),
                description: .set("text"),
                epicStateID: .set(Epic.State.ID(7001)),
                externalID: .set("external"),
                name: .set("name"),
                plannedStartDate: .set(date),
                requestedByID: .set(member),
                startedAtOverride: .set(date),
                followerIDs: everything,
                objectiveIDs: CollectionMutation(
                    replacement: [Objective.ID(1)], additions: [Objective.ID(1)], removals: [Objective.ID(1)]),
                ownerIDs: everything,
                teamIDs: CollectionMutation(replacement: [team], additions: [team], removals: [team])
            )
        )

        let body = try #require(transport.requests.first?.httpBody)
        let keys = Set(try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any]).keys)

        #expect(
            keys == [
                "archived", "completed_at_override", "deadline", "description", "epic_state_id", "external_id", "name",
                "planned_start_date", "requested_by_id", "started_at_override",
                "follower_ids", "follower_ids_add", "follower_ids_remove",
                "objective_ids", "objective_ids_add", "objective_ids_remove",
                "owner_ids", "owner_ids_add", "owner_ids_remove",
                "team_ids", "team_ids_add", "team_ids_remove",
            ])
        #expect(keys.count == 22)
        #expect(!keys.contains { $0.localizedCaseInsensitiveContains("label") })
    }

    @Test(arguments: [
        ("name", ""),
        ("name", String(repeating: "n", count: 257)),
        ("description", String(repeating: "d", count: 100_001)),
        ("external_id", String(repeating: "e", count: 129)),
    ])
    func aValueOutsideTheLimitIsRejectedBeforeAnythingIsSent(field: String, value: String) async throws {
        let transport = MockTransport()
        let update: Epic.Update =
            switch field {
            case "name": .init(name: .set(value))
            case "description": .init(description: .set(value))
            default: .init(externalID: .set(value))
            }

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(Epic.ID(101)).update(with: update)
        }

        guard case .validation(let rejected?, nil)? = error else {
            Issue.record("Expected a local validation error, got \(String(describing: error))")
            return
        }

        #expect(rejected.map(\.name) == [field])
        #expect(transport.requests.isEmpty)
    }

    @Test func everyViolationIsNamedTogether() async throws {
        let transport = MockTransport()

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).epics(Epic.ID(101)).update(
                with: .init(
                    description: .set(String(repeating: "d", count: 100_001)),
                    externalID: .set(String(repeating: "e", count: 129)), name: .set(""))
            )
        }

        guard case .validation(let rejected?, nil)? = error else {
            Issue.record("Expected a local validation error, got \(String(describing: error))")
            return
        }

        #expect(Set(rejected.map(\.name)) == ["name", "description", "external_id"])
    }

    @Test func theLimitsThemselvesAreAccepted() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module))

        _ = try await testClient(transport).epics(Epic.ID(101)).update(
            with: .init(
                description: .set(String(repeating: "d", count: 100_000)),
                externalID: .set(String(repeating: "e", count: 128)),
                name: .set(String(repeating: "n", count: 256))
            )
        )

        #expect(transport.requests.count == 1)
    }

    @Test func aMissingEpicMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "PATCH", path: "/api/v4/acme/epics/999", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).epics(Epic.ID(999)).update(with: .init(name: .set("x")))
        }
    }

    @Test func aRejectedUpdateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "PATCH", path: "/api/v4/acme/epics/101", status: 422, message: nil)
            )
        ) {
            _ = try await testClient(transport).epics(Epic.ID(101)).update(with: .init(name: .set("x")))
        }
    }
}
