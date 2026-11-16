import Foundation
import ShortcutKit
import Testing

@Suite struct EpicFieldsTests {
    /// What a list of epics asked for before field selection existed, so the preset keeps the same request.
    @Test func theSummaryPresetAsksForWhatAListOfEpicsAlwaysDid() {
        #expect(
            Fields<Epic.Field>.summary.names == [
                "id", "name", "description", "epic_state", "healths", "stories", "owners", "followers", "comments",
                "objectives", "updated_at", "completed_at",
            ])
    }

    @Test func theDetailPresetAddsTheFlagsDatesRequesterLabelsAndTeams() {
        let summary = Fields<Epic.Field>.summary.names ?? []
        let detail = Fields<Epic.Field>.detail.names ?? []

        #expect(detail.starts(with: summary))
        #expect(
            Array(detail.dropFirst(summary.count)) == [
                "app_url", "archived", "started", "completed", "deadline", "planned_start_date", "started_at",
                "requester", "labels", "teams",
            ])
    }

    @Test func theBasicPresetIsTheNameAndTheState() {
        #expect(Fields<Epic.Field>.basic.names == ["id", "name", "epic_state"])
    }

    @Test func theFieldsTheDetailPresetLeavesOutAreStillAvailable() {
        let wider = Fields<Epic.Field>.detail.adding(.externalID, .mentionedMembers)

        #expect(wider.names?.suffix(2) == ["external_id", "mentioned_members"])
    }

    /// Spec: the `Epic` schema lists these fields, and the V4 `fields` parameter names them.
    /// Observed: Fixtures/epics/entity.all-fields.json holds every field, written from the spec shape.
    /// Discrepancy: not yet checked against a live response.
    @Test func everyFieldTheModelDecodesCanBeAskedForAndEveryRequestableFieldIsDecoded() throws {
        let data = try Fixture.data(named: "epics/entity.all-fields", in: .module)
        let wrapper = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let keys = Set(try #require(wrapper["entity"] as? [String: Any]).keys)

        #expect(keys == Set(Epic.Field.allCases.map(\.rawValue)))

        let epic = try ResponseDecoder.make().decode(EntityResponse<Epic.Entity>.self, from: data).entity

        #expect(epic.name != nil)
        #expect(epic.description != nil)
        #expect(epic.state != nil)
        #expect(epic.healths != nil)
        #expect(epic.stories != nil)
        #expect(epic.owners != nil)
        #expect(epic.followers != nil)
        #expect(epic.comments != nil)
        #expect(epic.objectives != nil)
        #expect(epic.updatedAt != nil)
        #expect(epic.appURL != nil)
        #expect(epic.isArchived != nil)
        #expect(epic.isStarted != nil)
        #expect(epic.isCompleted != nil)
        #expect(epic.plannedStartDate != nil)
        #expect(epic.startedAt != nil)
        #expect(epic.labels != nil)
        #expect(epic.teams != nil)
        #expect(epic.uri != nil)
        #expect(epic.externalID == "ext-101")
        #expect(epic.createdAt != nil)
        #expect(epic.startedAtOverride != nil)
        #expect(epic.mentionedMembers != nil)
        #expect(epic.mentionedTeams != nil)

        // These four are null in the fixture, which is how the API sends a value that is not set.
        #expect(epic.completedAt == nil)
        #expect(epic.deadline == nil)
        #expect(epic.requester == nil)
        #expect(epic.completedAtOverride == nil)
    }

    @Test func theHealthStateAndWorkflowFieldsCarryTheNamesTheAPIUses() {
        #expect(Fields<Epic.Health.Field>([.status, .objective]).names == ["id", "status", "objective"])
        #expect(Fields<Epic.State.Field>([.kind, .position]).names == ["id", "position", "type"])
        #expect(
            Fields<Epic.Workflow.Field>([.states, .defaultState]).names == ["id", "default_epic_state", "epic_states"])
    }
}
