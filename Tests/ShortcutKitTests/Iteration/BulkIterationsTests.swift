import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkIterationsTests {
    private static let sprint13 = Iteration.ID(694)
    private static let sprint12 = Iteration.ID(693)
    private let start = CalendarDay(year: 2027, month: 3, day: 1)
    private let end = CalendarDay(year: 2027, month: 3, day: 14)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/iterations/bulk` takes `{"iterations": [...]}` with 1 to 100 items, each the
    /// same as a single create's body. It takes `limit`, `order_by` (`updated_at`, `start_date`), `order_dir`, `filter`
    /// (`all`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/iterations/bulk-created.json, redacted from a live response. The page holds only the
    /// iterations created, newest first, not in the order they were sent, and `limit` as large as their number puts
    /// them all on it. An invalid item answers 400 and creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachIterationIsSentUnderIterationsAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).iterations.create([
            .init(name: "Sprint 12", startDate: start, endDate: end, description: "First."),
            .init(
                name: "Sprint 13", startDate: CalendarDay(year: 2027, month: 3, day: 15),
                endDate: CalendarDay(year: 2027, month: 3, day: 28)),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/iterations/bulk",
            query: ["limit": "2", "fields": everyIterationField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"iterations":[{"description":"First.","end_date":"2027-03-14","name":"Sprint 12",\
                "start_date":"2027-03-01"},{"end_date":"2027-03-28","name":"Sprint 13",\
                "start_date":"2027-03-15"}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.sprint13, Self.sprint12])
        #expect(page.items.map(\.name) == ["Sprint 13", "Sprint 12"])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).iterations.create(
            [.init(name: "Sprint 12", startDate: start, endDate: end)], BulkIterationName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Sprint 13", "Sprint 12"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let iterations = (0..<count).map { Iteration.Create(name: "Sprint \($0)", startDate: start, endDate: end) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "iterations", reason: "must be 1 to 100 iterations")], response: nil)
        ) {
            _ = try await testClient(transport).iterations.create(iterations)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIterationOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "iterations[1].name", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).iterations.create([
                .init(name: "Fine", startDate: start, endDate: end), .init(name: "", startDate: start, endDate: end),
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
                response: .init(method: "POST", path: "/api/v4/acme/iterations/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).iterations.create([
                .init(name: "Sprint 12", startDate: start, endDate: end)
            ])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/iterations/bulk` takes `{"iterations": [...]}` with 1 to 100 items, each an
    /// `id` and the fields of a single update. It takes the list parameters and answers 200 with a page of the updated
    /// iterations.
    /// Observed: Fixtures/iterations/bulk-updated.json, redacted from a live response. An id that is not an iteration
    /// answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/bulk-updated", in: .module))

        let page = try await testClient(transport).iterations.update([
            .init(id: Self.sprint13, fields: .init(description: .set("Changed."), name: .set("Sprint 12 renamed"))),
            .init(id: Self.sprint12, fields: .init(endDate: .set(CalendarDay(year: 2027, month: 4, day: 4)))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/iterations/bulk",
            query: ["limit": "2", "fields": everyIterationField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"iterations":[{"description":"Changed.","id":694,"name":"Sprint 12 renamed"},\
                {"end_date":"2027-04-04","id":693}]}
                """
        )
        #expect(page.items.map(\.name) == ["Sprint 12 renamed", "Sprint 12"])
        #expect(page.items[1].endDate == "2027-04-04")
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("iterations/bulk-updated", in: .module))

        _ = try await testClient(transport).iterations.update([.init(id: Self.sprint12, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"iterations":[{"id":693}]}"#)
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { Iteration.BulkUpdate(id: Iteration.ID($0 + 1), fields: Iteration.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "iterations", reason: "must be 1 to 100 iterations")], response: nil)
        ) {
            _ = try await testClient(transport).iterations.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "iterations[1].name", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).iterations.update([
                .init(id: Self.sprint12, fields: .init()), .init(id: Self.sprint13, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAnIterationMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/iterations/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).iterations.update([
                .init(id: Iteration.ID(999_999_999), fields: .init())
            ])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/iterations/bulk` takes `{"iteration_ids": [...]}` with 1 to 100 ids, and
    /// answers 204.
    /// Observed: the iterations are deleted with a 204. An id that is not an iteration answers 422 and deletes none of
    /// them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderIterationIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).iterations.delete([Self.sprint12, Self.sprint13])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/iterations/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"iteration_ids":[693,694]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "iteration_ids", reason: "must be 1 to 100 iterations")], response: nil)
        ) {
            try await testClient(transport).iterations.delete((0..<count).map { Iteration.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAnIterationMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid param: iteration_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/iterations/bulk", status: 422,
                    message: "Invalid param: iteration_ids=|999999999|"))
        ) {
            try await testClient(transport).iterations.delete([Iteration.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just an iteration's name.
@Entity(Iteration.Field.self)
private struct BulkIterationName {
    let id: Iteration.ID
    let name: String
}
