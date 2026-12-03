import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkStoriesTests {
    private let state = WorkflowState.ID(500_000_330)
    private static let runbook = Story.ID(713)
    private static let email = Story.ID(714)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/stories/bulk` takes `{"stories": [...]}` with 1 to 100 items, each the same as
    /// a single create's body. It takes `limit`, `order_by` (`updated_at`, `position`, `created_at`), `order_dir`,
    /// `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/stories/bulk-created.json, redacted from a live response. The page holds only the stories
    /// created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachStoryIsSentUnderStoriesAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).stories.create([
            .init(
                name: "Write the runbook", workflowStateID: state, description: "Write the runbook.", estimate: 2,
                storyType: .chore),
            .init(name: "Draft the welcome email", workflowStateID: state),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/stories/bulk",
            query: ["limit": "2", "fields": everyStoryField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"stories":[{"description":"Write the runbook.","estimate":2,"name":"Write the runbook",\
                "story_type":"chore","workflow_state_id":500000330},{"name":"Draft the welcome email",\
                "workflow_state_id":500000330}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.runbook, Self.email])
        #expect(page.items.map(\.name) == ["Write the runbook", "Draft the welcome email"])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).stories.create(
            [.init(name: "Write", workflowStateID: state)], BulkStoryName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Write the runbook", "Draft the welcome email"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let stories = (0..<count).map { Story.Create(name: "Story \($0)", workflowStateID: state) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "stories", reason: "must be 1 to 100 stories")], response: nil)
        ) {
            _ = try await testClient(transport).stories.create(stories)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aStoryOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "stories[1].name", reason: "must be 1 to 512 characters")], response: nil)
        ) {
            _ = try await testClient(transport).stories.create([
                .init(name: "Fine", workflowStateID: state), .init(name: "", workflowStateID: state),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 400))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "POST", path: "/api/v4/acme/stories/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).stories.create([.init(name: "Write", workflowStateID: state)])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/stories/bulk` takes `{"stories": [...]}` with 1 to 100 items, each an `id`
    /// and the fields of a single update. It takes the list parameters and answers 200 with a page of the updated
    /// stories.
    /// Observed: Fixtures/stories/bulk-updated.json, redacted from a live response. The page leaves out a story the
    /// update archived unless `filter=include_archived` is sent, which the SDK does only when asked to, which the
    /// SDK does only when asked to, and an id that is not a story answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/bulk-updated", in: .module))

        let page = try await testClient(transport).stories.update([
            .init(id: Self.runbook, fields: .init(estimate: .set(5), name: .set("Write the runbook v2"))),
            .init(id: Self.email, fields: .init(archived: .set(true))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/stories/bulk",
            query: ["limit": "2", "fields": everyStoryField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"stories":[{"estimate":5,"id":713,"name":"Write the runbook v2"},\
                {"archived":true,"id":714}]}
                """
        )
        #expect(page.items.map(\.archived) == [false, true])
        #expect(page.items[0].estimate == 5)
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/bulk-updated", in: .module))

        _ = try await testClient(transport).stories.update([.init(id: Self.runbook, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"stories":[{"id":713}]}"#)
    }

    @Test func archivedOnesAreOnThePageWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/bulk-updated", in: .module))

        _ = try await testClient(transport).stories.update([.init(id: Self.runbook, fields: .init())], archived: .include)

        expectRequest(
            transport.requests.first,
            query: ["limit": "1", "filter": "include_archived", "fields": everyStoryField])
    }
    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { Story.BulkUpdate(id: Story.ID($0 + 1), fields: Story.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "stories", reason: "must be 1 to 100 stories")], response: nil)
        ) {
            _ = try await testClient(transport).stories.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "stories[1].name", reason: "must be 1 to 512 characters")], response: nil)
        ) {
            _ = try await testClient(transport).stories.update([
                .init(id: Self.runbook, fields: .init()), .init(id: Self.email, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAStoryMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/stories/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).stories.update([.init(id: Story.ID(999_999_999), fields: .init())])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/stories/bulk` takes `{"story_ids": [...]}` with 1 to 100 ids and `force`,
    /// and answers 204.
    /// Observed: stories are deleted with a 204. A story that is not archived answers 422 unless `force=true` is sent,
    /// and an id that is not a story answers 422 and deletes none of them.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderStoryIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories.delete([Self.runbook, Self.email])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/stories/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"story_ids":[713,714]}"#
        )
    }

    @Test func forceIsSentWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories.delete([Self.runbook], force: true)

        expectRequest(transport.requests.first, query: ["force": "true"], json: #"{"story_ids":[713]}"#)
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "story_ids", reason: "must be 1 to 100 stories")], response: nil)
        ) {
            try await testClient(transport).stories.delete((0..<count).map { Story.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aStoryThatIsNotArchivedMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "DELETE", path: "/api/v4/acme/stories/bulk", status: 422, message: nil))
        ) {
            try await testClient(transport).stories.delete([Self.runbook])
        }
    }
}

/// A model of the tests' own: just a story's name.
@Entity(Story.Field.self)
private struct BulkStoryName {
    let id: Story.ID
    let name: String
}
