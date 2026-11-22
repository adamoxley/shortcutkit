import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ProjectWriteTests {
    private let fullFields =
        "id,name,description,abbreviation,archived,color,external_id,iteration_length,show_thermometer,"
        + "days_to_thermometer,start_time,workflow,created_at,updated_at,app_url,uri,followers,stories"
    private static let id = Project.ID(301)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/projects` requires `name` (1 to 2,048 characters) and takes
    /// `abbreviation` (at most 63), `color`, `description` (at most 100,000), `external_id` (at most 128),
    /// `follower_ids`, `iteration_length`, `start_time` and `workflow_id`. It answers 201 with
    /// `{"entity": Project}`.
    /// Observed: Fixtures/projects/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsOnlyTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/entity", in: .module, status: 201))

        let project = try await testClient(transport).projects.create(.init(name: "Billing"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/projects",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Billing"}"#
        )
        #expect(project.id.rawValue == 301)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/entity", in: .module, status: 201))
        let follower = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

        _ = try await testClient(transport).projects.create(
            .init(
                name: "Billing", abbreviation: "BIL", color: "#6515dd", description: "Billing work.",
                externalID: "bil-1", followerIDs: [follower], iterationLength: 2,
                startTime: Date(timeIntervalSince1970: 0), workflowID: Workflow.ID(500)),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: ##"{"abbreviation":"BIL","color":"#6515dd","description":"Billing work.","external_id":"bil-1","##
                + ##""follower_ids":["00000000-0000-4000-8000-000000000001"],"iteration_length":2,"##
                + ##""name":"Billing","start_time":"1970-01-01T00:00:00Z","workflow_id":500}"##
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 2,048 characters"),
                    .init(name: "abbreviation", reason: "must be at most 63 characters"),
                    .init(name: "color", reason: "must be a hex code such as #6515dd"),
                    .init(name: "external_id", reason: "must be at most 128 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).projects.create(
                .init(
                    name: "", abbreviation: String(repeating: "a", count: 64), color: "red",
                    externalID: String(repeating: "x", count: 129)))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/projects/{project-public-id}` takes `abbreviation`, `color` and
    /// `description` (all nullable), `archived`, `days_to_thermometer`, `name`, `show_thermometer`, and `follower_ids`
    /// with an `_add` and `_remove` form. It answers `{"entity": Project}`.
    /// Observed: Fixtures/projects/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/entity", in: .module))

        _ = try await testClient(transport).projects(Self.id).update(
            with: .init(archived: .set(true), name: .set("Payments"), showThermometer: .set(true)))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/projects/301",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"archived":true,"name":"Payments","show_thermometer":true}"#
        )
    }

    @Test func theNullableFieldsCanBeClearedAndFollowersAdded() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/entity", in: .module))
        let added = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

        _ = try await testClient(transport).projects(Self.id).update(
            with: .init(abbreviation: .clear, color: .clear, description: .clear, followerIDs: .add([added])))

        expectRequest(
            transport.requests.first,
            json: ##"{"abbreviation":null,"color":null,"description":null,"##
                + ##""follower_ids_add":["00000000-0000-4000-8000-000000000001"]}"##
        )
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/entity", in: .module))

        _ = try await testClient(transport).projects(Self.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aBadNameOrColorIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 2,048 characters"),
                    .init(name: "color", reason: "must be a hex code such as #6515dd"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).projects(Self.id).update(
                with: .init(color: .set("#fff"), name: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/projects/{project-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingAProjectSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).projects(Self.id).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/projects/301", query: [:])
    }

    @Test func deletingAMissingProjectMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/projects/1", status: 404, message: nil))
        ) {
            try await testClient(transport).projects(Project.ID(1)).delete()
        }
    }
}
