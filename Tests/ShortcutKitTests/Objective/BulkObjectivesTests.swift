import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkObjectivesTests {
    private static let grow = Objective.ID(708)
    private static let retain = Objective.ID(709)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/objectives/bulk` takes `{"objectives": [...]}` with 1 to 100 items, each the
    /// same as a single create's body. It takes `limit`, `order_by` (`updated_at`), `order_dir`, `filter`
    /// (`exclude_archived`, `include_archived`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/objectives/bulk-created.json, redacted from a live response. The page holds only the
    /// objectives created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and
    /// creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachObjectiveIsSentUnderObjectivesAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).objectives.create([
            .init(name: "Grow the business", description: "Grow the business."), .init(name: "Retain customers"),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/objectives/bulk",
            query: ["limit": "2", "fields": everyObjectiveField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"objectives":[{"description":"Grow the business.","name":"Grow the business"},\
                {"name":"Retain customers"}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.grow, Self.retain])
        #expect(page.items.map(\.name) == ["Grow the business", "Retain customers"])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).objectives.create([.init(name: "Grow")], BulkObjectiveName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Grow the business", "Retain customers"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let objectives = (0..<count).map { Objective.Create(name: "Objective \($0)") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "objectives", reason: "must be 1 to 100 objectives")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.create(objectives)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anObjectiveOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "objectives[1].name", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.create([.init(name: "Fine"), .init(name: "")])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 400))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "POST", path: "/api/v4/acme/objectives/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).objectives.create([.init(name: "Grow")])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/objectives/bulk` takes `{"objectives": [...]}` with 1 to 100 items, each an
    /// `id` and the fields of a single update. It takes the list parameters and answers 200 with a page of the updated
    /// objectives.
    /// Observed: Fixtures/objectives/bulk-updated.json, redacted from a live response. The page leaves out an
    /// objective the update archived unless `filter=include_archived` is sent, which the SDK does only when asked
    /// to, which the SDK does only when asked to, and an id that is not an objective answers 422 and applies none
    /// of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/bulk-updated", in: .module))

        let page = try await testClient(transport).objectives.update([
            .init(id: Self.grow, fields: .init(description: .set("Changed."), name: .set("Grow the business faster"))),
            .init(id: Self.retain, fields: .init(archived: .set(true))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/objectives/bulk",
            query: ["limit": "2", "fields": everyObjectiveField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"objectives":[{"description":"Changed.","id":708,"name":"Grow the business faster"},\
                {"archived":true,"id":709}]}
                """
        )
        #expect(page.items.map(\.archived) == [false, true])
        #expect(page.items[0].name == "Grow the business faster")
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/bulk-updated", in: .module))

        _ = try await testClient(transport).objectives.update([.init(id: Self.grow, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"objectives":[{"id":708}]}"#)
    }

    @Test func archivedOnesAreOnThePageWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("objectives/bulk-updated", in: .module))

        _ = try await testClient(transport).objectives.update([.init(id: Self.grow, fields: .init())], archived: .include)

        expectRequest(
            transport.requests.first,
            query: ["limit": "1", "filter": "include_archived", "fields": everyObjectiveField])
    }
    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { Objective.BulkUpdate(id: Objective.ID($0 + 1), fields: Objective.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "objectives", reason: "must be 1 to 100 objectives")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "objectives[1].name", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).objectives.update([
                .init(id: Self.grow, fields: .init()), .init(id: Self.retain, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAnObjectiveMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/objectives/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).objectives.update([
                .init(id: Objective.ID(999_999_999), fields: .init())
            ])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/objectives/bulk` takes `{"objective_ids": [...]}` with 1 to 100 ids, and
    /// answers 204.
    /// Observed: objectives are deleted with a 204, archived or not. An id that is not an objective answers 422 and
    /// deletes none of them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderObjectiveIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).objectives.delete([Self.grow, Self.retain])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/objectives/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"objective_ids":[708,709]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "objective_ids", reason: "must be 1 to 100 objectives")], response: nil)
        ) {
            try await testClient(transport).objectives.delete((0..<count).map { Objective.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAnObjectiveMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid param: objective_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/objectives/bulk", status: 422,
                    message: "Invalid param: objective_ids=|999999999|"))
        ) {
            try await testClient(transport).objectives.delete([Objective.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just an objective's name.
@Entity(Objective.Field.self)
private struct BulkObjectiveName {
    let id: Objective.ID
    let name: String
}
