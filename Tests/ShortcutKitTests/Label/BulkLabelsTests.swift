import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkLabelsTests {
    private let fullFields =
        "id,name,description,color,archived,created_at,updated_at,app_url,uri,external_id,epics,stories"
    private static let growth = Label.ID(698)
    private static let retention = Label.ID(699)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/labels/bulk` takes `{"labels": [...]}` with 1 to 100 items, each the same as
    /// a single create's body. It takes `limit`, `order_by` (`name`, `updated_at`, `created_at`), `order_dir`, `filter`
    /// (`exclude_archived`, `include_archived`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/labels/bulk-created.json, redacted from a live response. The page holds only the labels
    /// created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachLabelIsSentUnderLabelsAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).labels.create([
            .init(name: "Growth", color: "#6515dd", description: "Growth work.", externalID: "growth-1"),
            .init(name: "Retention"),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/labels/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"labels":[{"color":"#6515dd","description":"Growth work.","external_id":"growth-1",\
                "name":"Growth"},{"name":"Retention"}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.growth, Self.retention])
        #expect(page.items.map(\.name) == ["Growth", "Retention"])
        #expect(page.items[0].color == "#6515dd")
        #expect(page.items[1].color == nil)
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).labels.create([.init(name: "Growth")], BulkLabelName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Growth", "Retention"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let labels = (0..<count).map { Label.Create(name: "Label \($0)") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "labels", reason: "must be 1 to 100 labels")], response: nil)
        ) {
            _ = try await testClient(transport).labels.create(labels)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aLabelOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "labels[1].name", reason: "must be 1 to 128 characters"),
                    .init(name: "labels[2].color", reason: "must be a hex code such as #6515dd"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).labels.create([
                .init(name: "Fine"), .init(name: ""), .init(name: "Colored", color: "red"),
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
                response: .init(method: "POST", path: "/api/v4/acme/labels/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).labels.create([.init(name: "Growth")])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/labels/bulk` takes `{"labels": [...]}` with 1 to 100 items, each an `id`
    /// and the fields of a single update. It takes the list parameters and answers 200 with a page of the updated
    /// labels.
    /// Observed: Fixtures/labels/bulk-updated.json, redacted from a live response. The page leaves out a label the
    /// update archived unless `filter=include_archived` is sent, which the SDK does only when asked to, which the
    /// SDK does only when asked to, and an id that is not a label answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/bulk-updated", in: .module))

        let page = try await testClient(transport).labels.update([
            .init(id: Self.growth, fields: .init(color: .clear, name: .set("Growth and retention"))),
            .init(id: Self.retention, fields: .init(archived: .set(true))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/labels/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"labels":[{"color":null,"id":698,"name":"Growth and retention"},\
                {"archived":true,"id":699}]}
                """
        )
        #expect(page.items.map(\.archived) == [false, true])
        #expect(page.items[0].color == nil)
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/bulk-updated", in: .module))

        _ = try await testClient(transport).labels.update([.init(id: Self.growth, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"labels":[{"id":698}]}"#)
    }

    @Test func archivedOnesAreOnThePageWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/bulk-updated", in: .module))

        _ = try await testClient(transport).labels.update([.init(id: Self.growth, fields: .init())], archived: .include)

        expectRequest(
            transport.requests.first,
            query: ["limit": "1", "filter": "include_archived", "fields": fullFields])
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { Label.BulkUpdate(id: Label.ID($0 + 1), fields: Label.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "labels", reason: "must be 1 to 100 labels")], response: nil)
        ) {
            _ = try await testClient(transport).labels.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "labels[1].name", reason: "must be 1 to 128 characters")], response: nil)
        ) {
            _ = try await testClient(transport).labels.update([
                .init(id: Self.growth, fields: .init()), .init(id: Self.retention, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotALabelMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/labels/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).labels.update([.init(id: Label.ID(999_999_999), fields: .init())])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/labels/bulk` takes `{"label_ids": [...]}` with 1 to 100 ids, and answers
    /// 204.
    /// Observed: labels are deleted with a 204, archived or not. An id that is not a label answers 422 and deletes none
    /// of them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderLabelIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).labels.delete([Self.growth, Self.retention])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/labels/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"label_ids":[698,699]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "label_ids", reason: "must be 1 to 100 labels")], response: nil)
        ) {
            try await testClient(transport).labels.delete((0..<count).map { Label.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotALabelMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: label_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/labels/bulk", status: 422,
                    message: "Invalid param: label_ids=|999999999|"))
        ) {
            try await testClient(transport).labels.delete([Label.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just a label's name.
@Entity(Label.Field.self)
private struct BulkLabelName {
    let id: Label.ID
    let name: String
}
