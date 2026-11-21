import Foundation
import ShortcutKit
import Testing

@Suite struct TeamWriteTests {
    private let slimFields = "id,name,app_url,uri"
    private let fullFields =
        "id,name,description,archived,mention_name,color,color_key,card_aging_mode,"
        + "card_aging_threshold_days,default_workflow,created_at,updated_at,app_url,uri,members,workflows"
    private static let id = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/teams` requires `name` (1 to 63 characters), `mention_name`
    /// (`^[a-z0-9._-]+$`) and `workflow_ids` (1 to 100), and takes `card_aging_mode`, `card_aging_threshold_days`,
    /// `color`, `color_key`, `default_workflow_id`, `description` and `member_ids`. It answers `{"entity": Team}`.
    /// Observed: Fixtures/teams/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsOnlyTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/entity", in: .module, status: 201))

        let team = try await testClient(transport).teams.create(
            .init(name: "Platform", mentionName: "platform", workflowIDs: [Workflow.ID(500)]))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/teams",
            query: ["fields": slimFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"mention_name":"platform","name":"Platform","workflow_ids":[500]}"#
        )
        #expect(team.name == "Platform")
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/entity", in: .module, status: 201))
        let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

        _ = try await testClient(transport).teams.create(
            .init(
                name: "Platform", mentionName: "platform", workflowIDs: [Workflow.ID(500)],
                cardAgingMode: .gradual, cardAgingThresholdDays: 14, color: "#6515dd", colorKey: .blue,
                defaultWorkflowID: Workflow.ID(500), description: "Builds the platform.", memberIDs: [member]),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: ##"{"card_aging_mode":"gradual","card_aging_threshold_days":14,"color":"#6515dd","##
                + ##""color_key":"blue","default_workflow_id":500,"description":"Builds the platform.","##
                + ##""member_ids":["00000000-0000-4000-8000-000000000001"],"mention_name":"platform","##
                + ##""name":"Platform","workflow_ids":[500]}"##
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 63 characters"),
                    .init(name: "mention_name", reason: "must be lower case letters, digits, '.', '_' or '-'"),
                    .init(name: "workflow_ids", reason: "must hold 1 to 100 workflows"),
                    .init(name: "color", reason: "must be a hex code such as #6515dd"),
                    .init(name: "description", reason: "must be at most 4,096 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).teams.create(
                .init(
                    name: "", mentionName: "Not Allowed", workflowIDs: [], color: "blue",
                    description: String(repeating: "a", count: 4_097)))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/teams/{team-public-id}` takes `archived`, `card_aging_mode`,
    /// `card_aging_threshold_days`, `color`, `color_key` and `default_workflow_id` (all nullable), `description`,
    /// `mention_name`, `name`, and `member_ids`, `workflow_ids` each with an `_add` and `_remove` form. It answers
    /// `{"entity": Team}`.
    /// Observed: Fixtures/teams/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/entity", in: .module))

        _ = try await testClient(transport).teams(Self.id).update(
            with: .init(archived: .set(true), name: .set("Core")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/teams/00000000-0000-4000-8000-000000000b01",
            query: ["fields": slimFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"archived":true,"name":"Core"}"#
        )
    }

    @Test func theNullableFieldsCanBeClearedAndMembersAddedAndWorkflowsRemoved() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/entity", in: .module))
        let added = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)

        _ = try await testClient(transport).teams(Self.id).update(
            with: .init(
                cardAgingMode: .clear, color: .clear, colorKey: .clear, defaultWorkflowID: .clear,
                memberIDs: .add([added]), workflowIDs: .remove([Workflow.ID(500)])))

        expectRequest(
            transport.requests.first,
            json: ##"{"card_aging_mode":null,"color":null,"color_key":null,"default_workflow_id":null,"##
                + ##""member_ids_add":["00000000-0000-4000-8000-000000000001"],"workflow_ids_remove":[500]}"##
        )
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/entity", in: .module))

        _ = try await testClient(transport).teams(Self.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aBadNameOrMentionNameIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 63 characters"),
                    .init(name: "mention_name", reason: "must be lower case letters, digits, '.', '_' or '-'"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).teams(Self.id).update(
                with: .init(mentionName: .set("Bad Name"), name: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }
}
