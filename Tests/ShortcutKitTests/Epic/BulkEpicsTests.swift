import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkEpicsTests {
    private static let first = Epic.ID(641)
    private static let second = Epic.ID(642)

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/epics/bulk` takes `{"epics": [...]}` with 1 to 100 items, each an `id` and
    /// the fields of a single update. It takes `limit`, `order_by` (`updated_at`), `order_dir`, `filter`
    /// (`exclude_archived`, `include_archived`) and `fields`, and answers 200 with a page of the updated epics.
    /// Observed: Fixtures/epics/bulk-updated.json, redacted from a live response. The page leaves out an epic the
    /// update archived unless `filter=include_archived` is sent, which the SDK does only when asked to, and an id
    /// that is not an epic answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/bulk-updated", in: .module))

        let page = try await testClient(transport).epics.update([
            .init(id: Self.first, fields: .init(description: .set("Changed again."))),
            .init(id: Self.second, fields: .init(archived: .set(true))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/epics/bulk",
            query: ["limit": "2", "fields": everyEpicField],
            headers: ["Content-Type": "application/json"],
            json: #"{"epics":[{"description":"Changed again.","id":641},{"archived":true,"id":642}]}"#
        )
        #expect(page.items.map(\.id) == [Self.first, Self.second])
        #expect(page.items.map(\.archived) == [false, true])
        #expect(page.items[0].name == "Launch the new onboarding")
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/bulk-updated", in: .module))

        _ = try await testClient(transport).epics.update([.init(id: Self.first, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"epics":[{"id":641}]}"#)
    }

    @Test func archivedOnesAreOnThePageWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/bulk-updated", in: .module))

        _ = try await testClient(transport).epics.update([.init(id: Self.first, fields: .init())], archived: .include)

        expectRequest(
            transport.requests.first,
            query: ["limit": "1", "filter": "include_archived", "fields": everyEpicField])
    }
    @Test func updatedEpicsCanBeReadAsAModelOfYourOwn() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/bulk-updated", in: .module))

        let page = try await testClient(transport).epics.update(
            [.init(id: Self.first, fields: .init(name: .set("Launch")))], BulkEpicName.self)

        expectRequest(
            transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Launch the new onboarding", "Retire the old flow"])
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { Epic.BulkUpdate(id: Epic.ID($0 + 1), fields: Epic.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "epics", reason: "must be 1 to 100 epics")], response: nil)
        ) {
            _ = try await testClient(transport).epics.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "epics[1].name", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).epics.update([
                .init(id: Self.first, fields: .init()), .init(id: Self.second, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAnEpicMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/epics/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).epics.update([.init(id: Epic.ID(999_999_999), fields: .init())])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/epics/bulk` takes `{"epic_ids": [...]}` with 1 to 100 ids and `force`, and
    /// answers 204.
    /// Observed: archived epics are deleted with a 204. An epic that is not archived answers 422
    /// `{"epic_ids":[{"message":"Cannot delete a non-archived Epic."}]}` unless `force=true` is sent, and an id that
    /// is not an epic answers 422 and deletes none of them.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderEpicIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).epics.delete([Self.first, Self.second])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/epics/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"epic_ids":[641,642]}"#
        )
    }

    @Test func forceIsSentWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).epics.delete([Self.first], force: true)

        expectRequest(transport.requests.first, query: ["force": "true"], json: #"{"epic_ids":[641]}"#)
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "epic_ids", reason: "must be 1 to 100 epics")], response: nil)
        ) {
            try await testClient(transport).epics.delete((0..<count).map { Epic.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anEpicThatIsNotArchivedMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"epic_ids":[{"message":"Cannot delete a non-archived Epic."}]}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "DELETE", path: "/api/v4/acme/epics/bulk", status: 422, message: nil))
        ) {
            try await testClient(transport).epics.delete([Self.first])
        }
    }
}

/// A model of the tests' own: just an epic's name.
@Entity(Epic.Field.self)
private struct BulkEpicName {
    let id: Epic.ID
    let name: String
}
