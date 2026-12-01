import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateStoryTests {
    private let id = Story.ID(5001)
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!)
    private let otherMember = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000002")!)
    private let date = ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z")!

    /// Spec: `PATCH /api/v4/{workspace-slug}/stories/{story-public-id}` takes 36 optional keys and no others, and
    /// answers `{"entity": {...}}`.
    /// Observed: Fixtures/stories/entity.all-fields.json is used as the response, written from the spec shape and
    /// not recorded.
    /// Discrepancy: the API answers 422 to a sub-task as the parent of a story, and to a story that has sub-tasks. This
    /// is documented on `Story.Update.parentStoryID`.
    @Test func aPartialUpdateSendsOnlyTheChangedFieldsAndDecodesTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        let story = try await testClient(transport).stories(id).update(with: .init(name: .set("Renamed")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/stories/5001",
            query: ["fields": everyStoryField],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Renamed"}"#
        )
        #expect(story.id == id)
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        _ = try await testClient(transport).stories(id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func clearingANullableFieldSendsNull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        _ = try await testClient(transport).stories(id).update(
            with: .init(
                deadline: .clear, epicID: .clear, estimate: .clear, iterationID: .clear, parentStoryID: .clear,
                projectID: .clear, teamID: .clear)
        )

        expectRequest(
            transport.requests.first,
            json: """
                {"deadline":null,"epic_id":null,"estimate":null,"iteration_id":null,"parent_story_id":null,
                 "project_id":null,"team_id":null}
                """
        )
    }

    @Test func aDateIsSentAsISO8601AndAnEstimateAsANumber() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        _ = try await testClient(transport).stories(id).update(with: .init(deadline: .set(date), estimate: .set(5)))

        expectRequest(transport.requests.first, json: #"{"deadline":"2026-12-01T00:00:00Z","estimate":5}"#)
    }

    @Test func aStoryCanBeMovedInItsWorkflowStateAndBetweenStates() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        _ = try await testClient(transport).stories(id).update(
            with: .init(
                setPosition: .set(.before(Story.ID(5002))), workflowStateID: .set(WorkflowState.ID(500_000_331))))

        expectRequest(
            transport.requests.first,
            json: """
                {"set_position":{"position":"before","anchor_story_id":5002},"workflow_state_id":500000331}
                """
        )
    }

    @Test func aListCanBeReplacedAddedToAndRemovedFromIndependently() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))

        _ = try await testClient(transport).stories(id).update(
            with: .init(
                externalLinks: .add([URL(string: "https://example.com/issues/42")!]),
                followerIDs: .replace(with: [member]),
                labelIDs: .remove([Label.ID(61)]),
                ownerIDs: .add([otherMember])
            )
        )

        expectRequest(
            transport.requests.first,
            json: """
                {"external_links_add":["https://example.com/issues/42"],
                 "follower_ids":["00000000-0000-4000-8000-000000000001"],
                 "label_ids_remove":[61],
                 "owner_ids_add":["00000000-0000-4000-8000-000000000002"]}
                """
        )
    }

    /// Every one of the spec's 36 keys has a typed representation, and nothing outside that list can be written.
    @Test func everyKeyTheAPIAcceptsCanBeSetAndNoOtherIsSent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/entity.all-fields", in: .module))
        let assignment = CustomFieldValue.Assignment(
            field: CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c01")!),
            value: CustomFieldValue.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c02")!))

        _ = try await testClient(transport).stories(id).update(
            with: .init(
                archived: .set(true),
                customFieldValues: CollectionMutation(
                    replacement: [assignment], additions: [assignment], removals: [assignment]),
                deadline: .set(date),
                description: .set("d"),
                epicID: .set(Epic.ID(101)),
                estimate: .set(1),
                externalID: .set("e"),
                externalLinks: CollectionMutation(
                    replacement: [URL(string: "https://a.test")!], additions: [URL(string: "https://a.test")!],
                    removals: [URL(string: "https://a.test")!]),
                fileIDs: CollectionMutation(replacement: [File.ID(1)], additions: [File.ID(1)], removals: [File.ID(1)]),
                followerIDs: CollectionMutation(replacement: [member], additions: [member], removals: [member]),
                iterationID: .set(Iteration.ID(1)),
                labelIDs: CollectionMutation(
                    replacement: [Label.ID(1)], additions: [Label.ID(1)], removals: [Label.ID(1)]),
                linkedFileIDs: CollectionMutation(
                    replacement: [LinkedFile.ID(1)], additions: [LinkedFile.ID(1)], removals: [LinkedFile.ID(1)]),
                name: .set("n"),
                ownerIDs: CollectionMutation(replacement: [member], additions: [member], removals: [member]),
                parentStoryID: .set(Story.ID(1)),
                projectID: .set(Project.ID(1)),
                requesterID: .set(member),
                setPosition: .set(.last),
                storyType: .set(.chore),
                teamID: .set(Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)),
                workflowStateID: .set(WorkflowState.ID(1))
            )
        )

        let body = try #require(transport.requests.first?.httpBody)
        let keys = Set(try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any]).keys)

        #expect(keys.count == 36)
        #expect(keys.contains("custom_field_values_add"))
        #expect(keys.contains("linked_file_ids_remove"))
        #expect(keys.contains("set_position"))
    }

    @Test(arguments: [
        ("name", ""),
        ("name", String(repeating: "n", count: 513)),
        ("description", String(repeating: "d", count: 100_001)),
        ("external_id", String(repeating: "e", count: 129)),
    ])
    func aValueOutsideTheLimitIsRejectedBeforeAnythingIsSent(field: String, value: String) async throws {
        let transport = MockTransport()
        let update: Story.Update =
            switch field {
            case "name": .init(name: .set(value))
            case "description": .init(description: .set(value))
            default: .init(externalID: .set(value))
            }

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).stories(id).update(with: update)
        }

        guard case .validation(let rejected?, nil)? = error else {
            Issue.record("Expected a local validation error, got \(String(describing: error))")
            return
        }

        #expect(rejected.map(\.name) == [field])
        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "PATCH", path: "/api/v4/acme/stories/999", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).update(with: .init(name: .set("x")))
        }
    }
}
