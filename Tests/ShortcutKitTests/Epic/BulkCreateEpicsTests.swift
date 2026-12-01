import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkCreateEpicsTests {
    /// Spec: `POST /api/v4/{workspace-slug}/epics/bulk` takes `{"epics": [...]}` with 1 to 100 items, each the same as a
    /// single create's body. It takes `limit` (1 to 100, default 10) and `fields`, and answers 201 with a page:
    /// `entities`, `current_items`, `current_page`, `total_items`, `total_pages` and `next_page_url` when more follow.
    /// Observed: Fixtures/epics/bulk-created.json is used as the response, written from the spec shape and not recorded.
    /// Discrepancy: the API answers 400, not 422, to an invalid item, and honours a `limit` as large as the number of epics. The
    /// `next_page_url` of the answer is `GET /epics?cursor=`.
    @Test func eachEpicIsSentUnderEpicsAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).epics.create([
            .init(name: "Launch the new onboarding"), .init(name: "Retire the old flow", description: "Cleanup."),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/epics/bulk",
            query: ["limit": "2", "fields": everyEpicField],
            headers: ["Content-Type": "application/json"],
            json: """
                {"epics":[{"name":"Launch the new onboarding"},\
                {"description":"Cleanup.","name":"Retire the old flow"}]}
                """
        )
        #expect(page.items.map(\.id.rawValue) == [101, 102])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).epics.create([.init(name: "Launch")], BulkEpicName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Launch the new onboarding", "Tidy the backlog"])
    }

    @Test(arguments: [0, 101])
    func aCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let epics = (0..<count).map { Epic.Create(name: "Epic \($0)") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "epics", reason: "must be 1 to 100 epics")], response: nil)
        ) {
            _ = try await testClient(transport).epics.create(epics)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aHundredEpicsAreSentWithAPageOfAHundred() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("epics/bulk-created", in: .module, status: 201))

        _ = try await testClient(transport).epics.create((0..<100).map { Epic.Create(name: "Epic \($0)") })

        expectRequest(transport.requests.first, query: ["limit": "100", "fields": everyEpicField])
    }

    @Test func anEpicOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "epics[1].name", reason: "must be 1 to 256 characters"),
                    .init(name: "epics[2].external_id", reason: "must be at most 128 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).epics.create([
                .init(name: "Fine"), .init(name: ""),
                .init(name: "Long id", externalID: String(repeating: "b", count: 129)),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "POST", path: "/api/v4/acme/epics/bulk", status: 422, message: nil))
        ) {
            _ = try await testClient(transport).epics.create([.init(name: "Launch")])
        }
    }
}

/// A model of the tests' own: just an epic's name.
@Entity(Epic.Field.self)
private struct BulkEpicName {
    let id: Epic.ID
    let name: String
}
