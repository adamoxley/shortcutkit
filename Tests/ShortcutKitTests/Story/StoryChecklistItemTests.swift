import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryChecklistItemTests {
    private let story = Story.ID(5001)
    private let fullFields =
        "id,description,completed,completed_at,created_at,updated_at,position,story,uri,external_id,"
        + "mentioned_members,mentioned_teams"
    private let path = "/api/v4/acme/stories/5001/checklist-items"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/checklist-items` takes `limit`, `cursor`,
    /// `order_by` (`position`), `order_dir`, `filter` (`all`), `ids` and `fields`, and answers a page of
    /// `ChecklistItem`. `completed_at`, `external_id` and `updated_at` are nullable.
    /// Observed: Fixtures/stories/checklist-items.list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.list", in: .module))

        let page = try await testClient(transport).stories(story).checklistItems.list()

        #expect(page.items.map(\.description) == ["Write the tests", "Ship it"])
        #expect(page.total == 3)
        #expect(page.nextCursor == "item-cursor-two")
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndANullDateIsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.list", in: .module))

        let page = try await testClient(transport).stories(story).checklistItems.list(.full)

        #expect(page.items[0].completed == false)
        #expect(page.items[0].completedAt == nil)
        #expect(page.items[0].updatedAt == nil)
        #expect(page.items[1].completedAt != nil)
        #expect(page.items[0].position == 1)
        #expect(page.items[0].story.name == "Add a welcome step")
        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.list", in: .module))

        let page = try await testClient(transport).stories(story).checklistItems.list(ItemDone.self)

        #expect(page.items.map(\.completed) == [false, true])
        expectRequest(transport.requests.first, query: ["fields": "id,completed"])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.list", in: .module))

        _ = try await testClient(transport).stories(story).checklistItems.list(
            limit: 5, order: .descending(.position), ids: [ChecklistItem.ID(8001), ChecklistItem.ID(8002)])

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "position", "order_dir": "desc", "ids": "8001,8002",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-items.list", in: .module))

        _ = try await testClient(transport).stories(story).checklistItems.list(after: "item-cursor-two")

        expectRequest(transport.requests.first, path: path, query: ["cursor": "item-cursor-two", "fields": fullFields])
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/checklist-items.list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=item-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var count = 0
        for try await _ in testClient(transport).stories(story).checklistItems.all(limit: 2) {
            count += 1
        }

        #expect(count == 2)
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "item-cursor-two", "fields": fullFields])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anEmptyIDListIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(fields: [.init(name: "ids", reason: "must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.list(ids: [])
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET .../checklist-items/{checklist-item-public-id}` answers `{"entity": ChecklistItem}`.
    /// Observed: Fixtures/stories/checklist-item.entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneItemDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-item.entity", in: .module))

        let item = try await testClient(transport).stories(story).checklistItems(ChecklistItem.ID(8001)).get(.full)

        #expect(item.description == "Write the tests")
        expectRequest(
            transport.requests.first, method: "GET", path: "\(path)/8001", query: ["fields": fullFields])
    }

    @Test func aMissingItemMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories/5001/checklist-items/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(story).checklistItems(ChecklistItem.ID(1)).get()
        }
    }

    // MARK: - Create

    /// Spec: `POST .../checklist-items` requires `description` (1 to 2,048 characters) and takes `completed`,
    /// `external_id` (at most 128) and `set_position`. It answers 201 with `{"entity": ChecklistItem}`.
    /// Observed: Fixtures/stories/checklist-item.entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsOnlyTheDescription() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-item.entity", in: .module, status: 201))

        let item = try await testClient(transport).stories(story).checklistItems.create(
            .init(description: "Write the tests"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: path,
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"description":"Write the tests"}"#
        )
        #expect(item.id.rawValue == 8001)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-item.entity", in: .module, status: 201))

        _ = try await testClient(transport).stories(story).checklistItems.create(
            .init(
                description: "Ship it", completed: true, externalID: "ext-1",
                setPosition: .after(ChecklistItem.ID(8001))),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: """
                {"completed":true,"description":"Ship it","external_id":"ext-1",\
                "set_position":{"anchor_checklist_item_id":8001,"position":"after"}}
                """
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "description", reason: "must be 1 to 2,048 characters"),
                    .init(name: "external_id", reason: "must be at most 128 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems.create(
                .init(description: "", externalID: String(repeating: "a", count: 129)))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH .../checklist-items/{checklist-item-public-id}` takes `completed`, `description` and
    /// `set_position`, and answers `{"entity": ChecklistItem}`.
    /// Observed: Fixtures/stories/checklist-item.entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-item.entity", in: .module))

        _ = try await testClient(transport).stories(story).checklistItems(ChecklistItem.ID(8001)).update(
            with: .init(completed: .set(true), setPosition: .set(.first)))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "\(path)/8001",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"completed":true,"set_position":{"position":"first"}}"#
        )
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/checklist-item.entity", in: .module))

        _ = try await testClient(transport).stories(story).checklistItems(ChecklistItem.ID(8001)).update(
            with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aDescriptionOutsideTheLimitIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "description", reason: "must be 1 to 2,048 characters")], response: nil)
        ) {
            _ = try await testClient(transport).stories(story).checklistItems(ChecklistItem.ID(8001)).update(
                with: .init(description: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE .../checklist-items/{checklist-item-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingAnItemSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories(story).checklistItems(ChecklistItem.ID(8001)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "\(path)/8001", query: [:])
    }

    @Test func deletingAMissingItemMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/stories/5001/checklist-items/1", status: 404, message: nil))
        ) {
            try await testClient(transport).stories(story).checklistItems(ChecklistItem.ID(1)).delete()
        }
    }
}

/// A model of the tests' own: just whether an item is done.
@Entity(ChecklistItem.Field.self)
private struct ItemDone {
    let id: ChecklistItem.ID
    let completed: Bool
}
