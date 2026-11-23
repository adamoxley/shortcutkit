import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CreateStoryTests {
    private let state = WorkflowState.ID(500_000_330)
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)
    private let date = ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z")!

    /// Spec: `POST /api/v4/{workspace-slug}/stories` requires `name` and `workflow_state_id`, takes 22 more optional
    /// fields, and answers `201` with `{"entity": {...}}`.
    /// Observed: Fixtures/stories/entity.all-fields.json is used as the response, written from the spec shape and
    /// not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStoryWithOnlyTheRequiredFieldsSendsOnlyThose() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module, status: 201))

        let story = try await testClient(transport).stories.create(
            .init(name: "Draft the welcome email", workflowStateID: state))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/stories",
            query: ["fields": everyStoryField],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Draft the welcome email","workflow_state_id":500000330}"#
        )
        #expect(story.id == Story.ID(5001))
    }

    private func everyField() -> Story.Create {
        Story.Create(
            name: "Everything",
            workflowStateID: state,
            archived: false,
            checklistItems: [.init(description: "Check the tone", completed: true, setPosition: .first)],
            customFieldValues: [
                .init(
                    field: CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c01")!),
                    value: CustomFieldValue.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c02")!))
            ],
            deadline: date,
            description: "All of it.",
            epicID: Epic.ID(101),
            estimate: 3,
            externalID: "EXT-1",
            externalLinks: [URL(string: "https://example.com/issues/42")!],
            fileIDs: [File.ID(41)],
            followerIDs: [member],
            iterationID: Iteration.ID(51),
            labelIDs: [Label.ID(61)],
            linkedFileIDs: [LinkedFile.ID(71)],
            ownerIDs: [member],
            projectID: Project.ID(81),
            requesterID: member,
            setPosition: .after(Story.ID(5002)),
            storyLinks: [.init(.blocks, object: Story.ID(5003)), .init(.relatesTo, subject: Story.ID(5004))],
            storyType: .bug,
            teamID: team
        )
    }

    @Test func everyFieldIsSentUnderTheKeyTheAPIUses() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module, status: 201))

        _ = try await testClient(transport).stories.create(everyField())

        let body = try #require(transport.requests.first?.httpBody)
        let object = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])

        #expect(object.count == 23)
        #expect(object["parent_story_id"] == nil)
        #expect(object["story_type"] as? String == "bug")
        #expect(object["deadline"] as? String == "2026-12-01T00:00:00Z")
        #expect(object["set_position"] as? [String: AnyHashable] == ["position": "after", "anchor_story_id": 5002])
        #expect(
            object["story_links"] as? [[String: AnyHashable]] == [
                ["verb": "blocks", "object_story_id": 5003],
                ["verb": "relates to", "subject_story_id": 5004],
            ])
        #expect(
            object["checklist_items"] as? [[String: AnyHashable]] == [
                ["description": "Check the tone", "completed": true, "set_position": ["position": "first"]]
            ])
        #expect(
            object["custom_field_values"] as? [[String: String]] == [
                [
                    "field_id": "00000000-0000-4000-8000-000000000c01",
                    "value_id": "00000000-0000-4000-8000-000000000c02",
                ]
            ])
    }

    @Test func fullAsksForEveryField() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module, status: 201))

        let story = try await testClient(transport).stories.create(.init(name: "Name", workflowStateID: state), .full)

        #expect(story.workflow.name == "Standard")
        expectRequest(transport.requests.first, query: ["fields": everyStoryField])
    }

    @Test(arguments: [
        ("name", ""),
        ("name", String(repeating: "n", count: 513)),
        ("description", String(repeating: "d", count: 100_001)),
        ("external_id", String(repeating: "e", count: 129)),
    ])
    func aValueOutsideTheLimitIsRejectedBeforeAnythingIsSent(field: String, value: String) async throws {
        let transport = MockTransport()
        let story: Story.Create =
            switch field {
            case "name": .init(name: value, workflowStateID: state)
            case "description": .init(name: "Name", workflowStateID: state, description: value)
            default: .init(name: "Name", workflowStateID: state, externalID: value)
            }

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories.create(story)
        }

        guard case .validation(let rejected?, nil)? = error else {
            Issue.record("Expected a local validation error, got \(String(describing: error))")
            return
        }

        #expect(rejected.map(\.name) == [field])
        #expect(transport.requests.isEmpty)
    }

    @Test func aChecklistItemOutsideTheLimitIsRejectedAndNamed() async throws {
        let transport = MockTransport()
        let story = Story.Create(
            name: "Name", workflowStateID: state, checklistItems: [.init(description: "ok"), .init(description: "")])

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories.create(story)
        }

        guard case .validation(let rejected?, nil)? = error else {
            Issue.record("Expected a local validation error, got \(String(describing: error))")
            return
        }

        #expect(rejected.map(\.name) == ["checklist_items[1].description"])
        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedStoryMapsToValidationFromTheAPI() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: "/api/v4/acme/stories", status: 422, message: nil))
        ) {
            _ = try await testClient(transport).stories.create(.init(name: "Name", workflowStateID: state))
        }
    }
}
