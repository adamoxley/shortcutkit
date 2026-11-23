import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SubtaskStoryTests {
    private let state = WorkflowState.ID(500)

    /// Spec: `POST /api/v4/{workspace-slug}/stories` takes `parent_story_id` ("the ID of the parent Story to associate
    /// with this Story (making the Story a sub-task)"). A story with `parent_story_id` is a sub-task.
    /// Observed against a live workspace: the answer is the new story, with `parent_story` set.
    /// Discrepancy: none known. Fixtures/stories/entity.all-fields.json is used as the response, written from the spec
    /// shape and not recorded.
    @Test func aSubtaskIsCreatedWithItsParentInTheBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module, status: 201))

        let story = try await testClient(transport).stories(Story.ID(5000)).subtasks.create(
            .init(name: "Write the tests", workflowStateID: state, description: "Cover the 422s."))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/stories",
            query: ["fields": everyStoryField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"description":"Cover the 422s.","name":"Write the tests","parent_story_id":5000,"workflow_state_id":500}
                """
        )
        #expect(story.id.rawValue == 5001)
    }

    @Test func theBodyKeysAreSortedSoTheParentSitsAmongThem() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module, status: 201))

        _ = try await testClient(transport).stories(Story.ID(5000)).subtasks.create(
            .init(name: "A", workflowStateID: state))

        let body = String(bytes: try #require(transport.requests.first?.httpBody), encoding: .utf8)
        #expect(body == #"{"name":"A","parent_story_id":5000,"workflow_state_id":500}"#)
    }

    @Test func anOrdinaryStoryHasNoParentInItsBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module, status: 201))

        _ = try await testClient(transport).stories.create(.init(name: "A", workflowStateID: state))

        let body = String(bytes: try #require(transport.requests.first?.httpBody), encoding: .utf8)
        #expect(body == #"{"name":"A","workflow_state_id":500}"#)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module, status: 201))

        let story = try await testClient(transport).stories(Story.ID(5000)).subtasks.create(
            .init(name: "A", workflowStateID: state), SubtaskName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
        #expect(!story.name.isEmpty)
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "name", reason: "must be 1 to 512 characters")], response: nil)
        ) {
            _ = try await testClient(transport).stories(Story.ID(5000)).subtasks.create(
                .init(name: "", workflowStateID: state))
        }

        #expect(transport.requests.isEmpty)
    }

    /// Observed against a live workspace: a sub-task as the parent answers 422 "parent_story_id is not a valid parent;
    /// it is a Sub-Task."
    @Test func aParentThatIsASubtaskMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"message":"parent_story_id is not a valid parent; it is a Sub-Task."}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "POST", path: "/api/v4/acme/stories", status: 422,
                    message: "parent_story_id is not a valid parent; it is a Sub-Task."))
        ) {
            _ = try await testClient(transport).stories(Story.ID(5001)).subtasks.create(
                .init(name: "A", workflowStateID: state))
        }
    }
}

/// A model of the tests' own: just a story's name.
@Entity(Story.Field.self)
private struct SubtaskName {
    let id: Story.ID
    let name: String
}
