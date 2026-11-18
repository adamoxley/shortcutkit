import Foundation
import ShortcutKit
import Testing

@Suite struct EpicFieldsTests {
    /// Spec: the `Epic` schema lists these fields, and the V4 `fields` parameter names them.
    /// Observed: Fixtures/epics/entity.all-fields.json holds every field, written from the spec shape.
    /// Discrepancy: not yet checked against a live response.
    @Test func everyFieldTheModelDecodesCanBeAskedForAndEveryRequestableFieldIsDecoded() throws {
        let data = try Fixture.data(named: "epics/entity.all-fields", in: .module)
        let wrapper = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let keys = Set(try #require(wrapper["entity"] as? [String: Any]).keys)

        #expect(keys == Set(Epic.Field.allCases.map(\.rawValue)))

        let epic = try ResponseDecoder.make().decode(EntityResponse<Epic.Full>.self, from: data).entity

        #expect(epic.id.rawValue == 101)
        #expect(epic.externalID == "ext-101")
        #expect(epic.uri.absoluteString.hasSuffix("/epics/101"))

        // These four are null in the fixture, which is how the API sends a value that is not set.
        #expect(epic.completedAt == nil)
        #expect(epic.deadline == nil)
        #expect(epic.requester == nil)
        #expect(epic.completedAtOverride == nil)
    }

    @Test func theHealthStateAndWorkflowFieldsCarryTheNamesTheAPIUses() {
        #expect(Fields<Epic.Health.Field>([.status, .objective]).names == ["id", "status", "objective"])
        #expect(Epic.Health.Slim.fields.names == ["id", "status", "created_at", "updated_at"])
        #expect(Epic.State.Slim.fields.names == ["id", "name", "type"])
        #expect(Fields<Epic.State.Field>([.type, .position]).names == ["id", "position", "type"])
        #expect(
            Fields<Epic.Workflow.Field>([.epicStates, .defaultEpicState]).names == [
                "id", "default_epic_state", "epic_states",
            ])
    }
}
