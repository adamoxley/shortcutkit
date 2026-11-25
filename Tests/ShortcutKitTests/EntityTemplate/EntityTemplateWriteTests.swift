import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EntityTemplateWriteTests {
    private let fullFields = "id,name,author,story_contents,created_at,updated_at,last_used_at,uri"
    private let deadline = Date(timeIntervalSince1970: 1_798_761_600)  // 2027-01-01T00:00:00Z
    private let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000a01")!)
    private let team = Team.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/entity-templates` requires `name` (1 to 128 characters) and
    /// `story_contents`, and takes `author_id`. It answers 201 with `{"entity": EntityTemplate}`.
    /// Observed: Fixtures/entity-templates/entity.json, the response to a create on the sandbox. An empty
    /// `story_contents` is accepted, an unknown `epic_id`, owner or author is 422, a description over 512 characters
    /// is 400, and a missing `name` or `story_contents` is 400 `missing-required-key`.
    /// Discrepancy: none.
    @Test func aCreateWithNothingInTheStoryStillSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module, status: 201))

        let template = try await testClient(transport).entityTemplates.create(
            .init(name: "Bug report", storyContents: .init()))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/entity-templates",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Bug report","story_contents":{}}"#
        )
        #expect(template.name == "SDK Sandbox sdkw rich")
    }

    private func everyField() -> EntityTemplate.Create {
        EntityTemplate.Create(
            name: "Everything",
            storyContents: .init(
                customFields: [
                    .init(
                        field: CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c01")!),
                        value: CustomFieldValue.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c02")!))
                ],
                deadline: deadline,
                description: "All of it.",
                epicID: Epic.ID(101),
                estimate: 3,
                externalLinks: [URL(string: "https://example.com/issues/42")!],
                fileIDs: [File.ID(41)],
                followerIDs: [member],
                iterationID: Iteration.ID(51),
                labelIDs: [Label.ID(61)],
                linkedFileIDs: [LinkedFile.ID(71)],
                name: "The story",
                ownerIDs: [member],
                storyType: .bug,
                subTasks: [.init(name: "Sub", ownerIDs: [member], workflowStateID: WorkflowState.ID(500_000_008))],
                teamID: team,
                tasks: [.init(description: "Check", complete: true, ownerIDs: [member])],
                workflowStateID: WorkflowState.ID(500_000_008)),
            authorID: member)
    }

    @Test func everyFieldIsSentUnderTheKeyTheAPIUses() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module, status: 201))

        _ = try await testClient(transport).entityTemplates.create(everyField())

        let body = try #require(transport.requests.first?.httpBody)
        let object = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        let contents = try #require(object["story_contents"] as? [String: Any])

        #expect(Set(object.keys) == ["name", "story_contents", "author_id"])
        #expect(
            Set(contents.keys) == [
                "custom_fields", "deadline", "description", "epic_id", "estimate", "external_links", "file_ids",
                "follower_ids", "iteration_id", "label_ids", "linked_file_ids", "name", "owner_ids", "story_type",
                "sub_tasks", "group_id", "tasks", "workflow_state_id",
            ])
        #expect(contents["deadline"] as? String == "2027-01-01T00:00:00Z")
        #expect(contents["group_id"] as? String == "00000000-0000-4000-8000-000000000b01")
        #expect(contents["story_type"] as? String == "bug")
        #expect(contents["external_links"] as? [String] == ["https://example.com/issues/42"])
        #expect(
            contents["custom_fields"] as? [[String: String]] == [
                [
                    "field_id": "00000000-0000-4000-8000-000000000c01",
                    "value_id": "00000000-0000-4000-8000-000000000c02",
                ]
            ])
        #expect(
            contents["tasks"] as? [[String: AnyHashable]] == [
                ["description": "Check", "complete": true, "owner_ids": ["00000000-0000-4000-8000-000000000a01"]]
            ])
        #expect(
            contents["sub_tasks"] as? [[String: AnyHashable]] == [
                [
                    "name": "Sub", "owner_ids": ["00000000-0000-4000-8000-000000000a01"],
                    "workflow_state_id": 500_000_008,
                ]
            ])
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 128 characters"),
                    .init(name: "story_contents.name", reason: "must be at most 512 characters"),
                    .init(name: "story_contents.description", reason: "must be at most 512 characters"),
                    .init(name: "story_contents.tasks[1].description", reason: "must be 1 to 2,048 characters"),
                    .init(name: "story_contents.sub_tasks[0].name", reason: "must be 1 to 512 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).entityTemplates.create(
                .init(
                    name: "",
                    storyContents: .init(
                        description: String(repeating: "x", count: 513),
                        name: String(repeating: "x", count: 513),
                        subTasks: [.init(name: "")],
                        tasks: [.init(description: "ok"), .init(description: "")])))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/entity-templates/{entity-template-public-id}` takes `name` and
    /// `story_contents`, whose lists also take `_add` and `_remove`. It answers `{"entity": EntityTemplate}`.
    /// Observed on the sandbox: a partial `story_contents` leaves the rest as it was. `null` clears `epic_id`,
    /// `iteration_id`, `group_id`, `project_id`, `estimate`, `deadline` and `workflow_state_id`; an empty list clears
    /// that list; `null` for `description`, `name` or `story_type` is 400.
    /// Discrepancy: none.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module))

        _ = try await testClient(transport).entityTemplates(EntityTemplateTests.id).update(
            with: .init(
                name: .set("Renamed"),
                storyContents: .set(.init(estimate: .set(5), labelIDs: .add([Label.ID(61)])))))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/entity-templates/00000000-0000-4000-8000-000000000E01",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Renamed","story_contents":{"estimate":5,"label_ids_add":[61]}}"#
        )
    }

    @Test func clearingAFieldSendsNullAndAnEmptyListSendsAnEmptyArray() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module))

        _ = try await testClient(transport).entityTemplates(EntityTemplateTests.id).update(
            with: .init(
                storyContents: .set(
                    .init(
                        deadline: .clear, epicID: .clear, estimate: .clear, iterationID: .clear,
                        ownerIDs: .replace(with: []), projectID: .clear, subTasks: .set([]), teamID: .clear,
                        tasks: .set([]), workflowStateID: .clear))))

        let body = try #require(transport.requests.first?.httpBody)
        let object = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        let contents = try #require(object["story_contents"] as? [String: Any])

        #expect(contents["deadline"] is NSNull)
        #expect(contents["epic_id"] is NSNull)
        #expect(contents["estimate"] is NSNull)
        #expect(contents["iteration_id"] is NSNull)
        #expect(contents["project_id"] is NSNull)
        #expect(contents["group_id"] is NSNull)
        #expect(contents["workflow_state_id"] is NSNull)
        #expect((contents["owner_ids"] as? [Any])?.isEmpty == true)
        #expect((contents["sub_tasks"] as? [Any])?.isEmpty == true)
        #expect((contents["tasks"] as? [Any])?.isEmpty == true)
        #expect(contents.count == 10)
    }

    @Test func aDeadlineInAnUpdateIsSentAsADate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module))

        _ = try await testClient(transport).entityTemplates(EntityTemplateTests.id).update(
            with: .init(storyContents: .set(.init(deadline: .set(deadline)))))

        expectRequest(transport.requests.first, json: #"{"story_contents":{"deadline":"2027-01-01T00:00:00Z"}}"#)
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module))

        _ = try await testClient(transport).entityTemplates(EntityTemplateTests.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aBadNameOrContentIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 128 characters"),
                    .init(name: "story_contents.description", reason: "must be at most 512 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).entityTemplates(EntityTemplateTests.id).update(
                with: .init(
                    name: .set(""),
                    storyContents: .set(.init(description: .set(String(repeating: "x", count: 513))))))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/entity-templates/{entity-template-public-id}` answers `204` with no
    /// body.
    /// Observed on the sandbox: `204`, then `404` for a get or another delete of the same template.
    /// Discrepancy: none.
    @Test func deletingATemplateSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).entityTemplates(EntityTemplateTests.id).delete()

        expectRequest(
            transport.requests.first, method: "DELETE",
            path: "/api/v4/acme/entity-templates/00000000-0000-4000-8000-000000000E01", query: [:])
    }

    @Test func deletingAMissingTemplateMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "DELETE", path: "/api/v4/acme/entity-templates/00000000-0000-4000-8000-000000000E01",
                    status: 404, message: nil))
        ) {
            try await testClient(transport).entityTemplates(EntityTemplateTests.id).delete()
        }
    }
}
