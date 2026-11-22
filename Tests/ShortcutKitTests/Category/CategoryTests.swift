import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CategoryTests {
    private let fullFields =
        "id,name,archived,color,"
        + "external_id,created_at,updated_at,uri"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/categories` takes `limit`, `cursor`, `order_by` (`name`, `updated_at`), `order_dir`,
    /// `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers a page of `Category`. `color` and `external_id` are nullable.
    /// Observed: Fixtures/categories/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/list", in: .module))

        let page = try await testClient(transport).categories.list()

        #expect(page.items.map(\.name) == ["Growth", "Retention"])
        #expect(page.nextCursor == "category-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/categories", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/list", in: .module))

        let page = try await testClient(transport).categories.list(.full)

        #expect(page.items[0].color == "#6515dd")
        #expect(page.items[0].externalID == "growth-1")
        #expect(page.items[0].archived == false)
        #expect(page.items[1].color == nil)
        #expect(page.items[1].externalID == nil)
        #expect(page.items[1].archived)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/list", in: .module))

        _ = try await testClient(transport).categories.list(limit: 5, order: .ascending(.name), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/list", in: .module))

        _ = try await testClient(transport).categories.list(after: "category-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/categories",
            query: ["cursor": "category-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("categories/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=category-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await category in testClient(transport).categories.all(limit: 2) {
            names.append(category.name)
        }

        #expect(names == ["Growth", "Retention"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "category-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/list", in: .module))

        let page = try await testClient(transport).categories.list(CategoryName.self)

        #expect(page.items.map(\.name) == ["Growth", "Retention"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).categories.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../objectives/{objective-public-id}/categories` takes the same parameters as `GET /categories` and answers a page of `Category`.
    /// Observed: Fixtures/categories/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anObjectivesCategoriesAreListedUnderTheObjective() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/list", in: .module))

        let page = try await testClient(transport).objectives(Objective.ID(9)).categories.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/objectives/9/categories",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/categories/{category-public-id}` answers `{"entity": Category}`.
    /// Observed: Fixtures/categories/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/entity", in: .module))

        let category = try await testClient(transport).categories(Category.ID(201)).get(.full)

        #expect(category.name == "Growth")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/categories/201", query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/categories/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).categories(Category.ID(1)).get()
        }
    }

    // MARK: - Objectives in a category

    /// Spec: `GET /api/v4/{workspace-slug}/categories/{category-public-id}/objectives` takes `order_by`
    /// (`updated_at`) and `filter` (`exclude_archived`, `include_archived`) and answers a page of `Objective`.
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCategorysObjectivesAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).categories(Category.ID(201)).objectives.list(
            limit: 5, order: .ascending(.updatedAt), archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/categories/201/objectives",
            query: [
                "limit": "5", "order_by": "updated_at", "order_dir": "asc", "filter": "include_archived",
                "fields": "id,name,app_url,uri",
            ]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a category's name.
@Entity(ShortcutKit.Category.Field.self)
private struct CategoryName {
    let id: ShortcutKit.Category.ID
    let name: String
}
