import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkChecklistItemsTests {
    private let fullFields =
        "id,description,completed,completed_at,created_at,updated_at,position,story,uri,external_id,"
        + "mentioned_members,mentioned_teams"
    private let story = Story.ID(5001)
    private let path = "/api/v4/acme/stories/5001/checklist-items/bulk"
    private static let first = ChecklistItem.ID(731)
    private static let second = ChecklistItem.ID(732)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/stories/{story-public-id}/checklist-items/bulk` takes
    /// `{"checklist_items": [...]}` with 1 to 100 items, each the same as a single create's body. It takes `limit`,
    /// `order_by` (`position`), `order_dir`, `filter` (`all`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/stories/checklist-items.bulk-created.json, redacted from a live response. The page holds only
    /// the items created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and
    /// creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachItemIsSentUnderChecklistItemsAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).stories(story).checklistItems.create([
            .init(description: "Write the tests"), .init(description: "Ship it", completed: true, externalID: "bulk-2"),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: path,
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"checklist_items":[{"description":"Write the tests"},\
                {"completed":true,"description":"Ship it","external_id":"bulk-2"}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.first, Self.second])
        #expect(page.items.map(\.description) == ["Write the tests", "Ship it"])
        #expect(page.items.map(\.completed) == [false, true])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).stories(story).checklistItems.create(
            [.init(description: "Write the tests")], BulkItemDescription.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,description"])
        #expect(page.items.map(\.description) == ["Write the tests", "Ship it"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let items = (0..<count).map { ChecklistItem.Create(description: "Item \($0)") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "checklist_items", reason: "must be 1 to 100 checklist items")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.create(items)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anItemOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "checklist_items[1].description", reason: "must be 1 to 2,048 characters")],
                response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.create([
                .init(description: "Fine"), .init(description: ""),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 400))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: path, status: 400, message: nil))
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.create([.init(description: "Write")])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/stories/{story-public-id}/checklist-items/bulk` takes
    /// `{"checklist_items": [...]}` with 1 to 100 items, each an `id` and the fields of a single update. It takes the
    /// list parameters and answers 200 with a page of the updated items.
    /// Observed: Fixtures/stories/checklist-items.bulk-updated.json, redacted from a live response. An id that is not an
    /// item of the story answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.bulk-updated", in: .module))

        let page = try await testClient(transport).stories(story).checklistItems.update([
            .init(id: Self.first, fields: .init(completed: .set(true))),
            .init(id: Self.second, fields: .init(description: .set("Ship it, then relax"))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: path,
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"checklist_items":[{"completed":true,"id":731},{"description":"Ship it, then relax","id":732}]}"#
        )
        #expect(page.items.map(\.description) == ["Write the tests", "Ship it, then relax"])
        #expect(page.items.map(\.completed) == [true, true])
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.bulk-updated", in: .module))

        _ = try await testClient(transport).stories(story).checklistItems.update([
            .init(id: Self.first, fields: .init())
        ])

        expectRequest(transport.requests.first, json: #"{"checklist_items":[{"id":731}]}"#)
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map {
            ChecklistItem.BulkUpdate(id: ChecklistItem.ID($0 + 1), fields: ChecklistItem.Update())
        }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "checklist_items", reason: "must be 1 to 100 checklist items")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "checklist_items[1].description", reason: "must be 1 to 2,048 characters")],
                response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.update([
                .init(id: Self.first, fields: .init()), .init(id: Self.second, fields: .init(description: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAnItemOfTheStoryMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "PATCH", path: path, status: 422, message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.update([
                .init(id: ChecklistItem.ID(999_999_999), fields: .init())
            ])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/stories/{story-public-id}/checklist-items/bulk` takes
    /// `{"checklist_item_ids": [...]}` with 1 to 100 ids, and answers 204.
    /// Observed: the items are deleted with a 204. An id that is not an item of the story answers 422 and deletes none
    /// of them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderChecklistItemIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories(story).checklistItems.delete([Self.first, Self.second])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: path,
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"checklist_item_ids":[731,732]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "checklist_item_ids", reason: "must be 1 to 100 checklist items")],
                response: nil)
        ) {
            try await testClient(transport).stories(story).checklistItems.delete(
                (0..<count).map { ChecklistItem.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAnItemOfTheStoryMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid param: checklist_item_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: path, status: 422,
                    message: "Invalid param: checklist_item_ids=|999999999|"))
        ) {
            try await testClient(transport).stories(story).checklistItems.delete([ChecklistItem.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just an item's description.
@Entity(ChecklistItem.Field.self)
private struct BulkItemDescription {
    let id: ChecklistItem.ID
    let description: String
}
