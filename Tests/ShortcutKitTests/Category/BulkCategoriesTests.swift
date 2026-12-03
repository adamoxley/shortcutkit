import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkCategoriesTests {
    private let fullFields =
        "id,name,archived,color,"
        + "external_id,created_at,updated_at,uri"

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/categories/bulk` takes `{"categories": [...]}` with 1 to 100 items, each the
    /// same as a single create's body. It takes `limit` (1 to 100, default 10) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/categories/bulk-created.json, redacted from a live response. A `limit` as large as the number
    /// of categories puts every new one on the page. An invalid item answers 400 and creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachCategoryIsSentUnderCategoriesAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).categories.create([
            .init(name: "Growth", color: "#6515dd", externalID: "growth-1"), .init(name: "Retention"),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/categories/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"categories":[{"color":"#6515dd","external_id":"growth-1","name":"Growth"},\
                {"name":"Retention"}]}
                """
        )
        #expect(page.items.map(\.id.rawValue) == [301, 302])
        #expect(page.items.map(\.name) == ["Growth", "Retention"])
        #expect(page.items[0].color == "#6515dd")
        #expect(page.items[1].color == nil)
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).categories.create([.init(name: "Growth")], BulkCategoryName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Growth", "Retention"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let categories = (0..<count).map { Category.Create(name: "Category \($0)") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "categories", reason: "must be 1 to 100 categories")], response: nil)
        ) {
            _ = try await testClient(transport).categories.create(categories)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aHundredCategoriesAreCreatedWithAPageOfAHundred() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/bulk-created", in: .module, status: 201))

        _ = try await testClient(transport).categories.create((0..<100).map { Category.Create(name: "Category \($0)") })

        expectRequest(transport.requests.first, query: ["limit": "100", "fields": fullFields])
    }

    @Test func aCategoryOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "categories[1].name", reason: "must be 1 to 128 characters"),
                    .init(name: "categories[2].color", reason: "must be a hex code such as #6515dd"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).categories.create([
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
                response: .init(method: "POST", path: "/api/v4/acme/categories/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).categories.create([.init(name: "Growth")])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/categories/bulk` takes `{"categories": [...]}` with 1 to 100 items, each an
    /// `id` and the fields of a single update (`name`, `color` or null, `archived`). It takes the list parameters and
    /// answers 200 with a page of the updated categories.
    /// Observed: Fixtures/categories/bulk-updated.json, redacted from a live response. The page leaves out a
    /// category the update archived unless `filter=include_archived` is sent, which the SDK does only when asked
    /// to, which the SDK does only when asked to, and an id that is not a category answers 422 and applies none of
    /// the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/bulk-updated", in: .module))

        let page = try await testClient(transport).categories.update([
            .init(id: Category.ID(301), fields: .init(color: .clear, name: .set("Growth and retention"))),
            .init(id: Category.ID(302), fields: .init(archived: .set(true))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/categories/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"categories":[{"color":null,"id":301,"name":"Growth and retention"},\
                {"archived":true,"id":302}]}
                """
        )
        #expect(page.items.map(\.id.rawValue) == [301, 302])
        #expect(page.items.map(\.archived) == [false, true])
        #expect(page.items[0].color == nil)
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/bulk-updated", in: .module))

        _ = try await testClient(transport).categories.update([.init(id: Category.ID(301), fields: .init())])

        expectRequest(transport.requests.first, json: #"{"categories":[{"id":301}]}"#)
    }

    @Test func archivedOnesAreOnThePageWhenAskedFor() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/bulk-updated", in: .module))

        _ = try await testClient(transport).categories.update([.init(id: Category.ID(301), fields: .init())], archived: .include)

        expectRequest(
            transport.requests.first,
            query: ["limit": "1", "filter": "include_archived", "fields": fullFields])
    }

    @Test func updatedCategoriesCanBeReadAsAModelOfYourOwn() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/bulk-updated", in: .module))

        let page = try await testClient(transport).categories.update(
            [.init(id: Category.ID(301), fields: .init(name: .set("Growth and retention")))], BulkCategoryName.self)

        expectRequest(
            transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Growth and retention", "Retention"])
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { Category.BulkUpdate(id: Category.ID($0 + 1), fields: Category.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "categories", reason: "must be 1 to 100 categories")], response: nil)
        ) {
            _ = try await testClient(transport).categories.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "categories[1].name", reason: "must be 1 to 128 characters")], response: nil)
        ) {
            _ = try await testClient(transport).categories.update([
                .init(id: Category.ID(301), fields: .init()),
                .init(id: Category.ID(302), fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotACategoryMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/categories/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).categories.update([.init(id: Category.ID(999_999_999), fields: .init())]
            )
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/categories/bulk` takes `{"category_ids": [...]}` with 1 to 100 ids of
    /// archived categories, and answers 204.
    /// Observed: a category that is not archived is deleted too, and an id that is not a category answers 422 and
    /// deletes none of them.
    /// Discrepancy: the spec says archived categories only, and the API deletes any. Validated against the live API.
    @Test func theIdsAreSentUnderCategoryIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).categories.delete([Category.ID(301), Category.ID(302)])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/categories/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"category_ids":[301,302]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "category_ids", reason: "must be 1 to 100 categories")], response: nil)
        ) {
            try await testClient(transport).categories.delete((0..<count).map { Category.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotACategoryMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: category_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/categories/bulk", status: 422,
                    message: "Invalid param: category_ids=|999999999|"))
        ) {
            try await testClient(transport).categories.delete([Category.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just a category's name.
@Entity(ShortcutKit.Category.Field.self)
private struct BulkCategoryName {
    let id: ShortcutKit.Category.ID
    let name: String
}
