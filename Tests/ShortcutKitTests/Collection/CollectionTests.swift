import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CollectionTests {
    private let fullFields =
        "id,name,archived,"
        + "favorited,parent_collection,created_at,uri"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/collections` takes `limit`, `cursor`, `order_by` (`name`, `created_at`), `order_dir`,
    /// `filter` (`exclude_archived`, `include_archived`, `favorited`) and `fields`, and answers a page of `Collection`. `parent_collection` is not marked nullable, but a top-level collection has no parent.
    /// Observed: Fixtures/collections/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/list", in: .module))

        let page = try await testClient(transport).collections.list()

        #expect(page.items.map(\.name) == ["Engineering", "Design"])
        #expect(page.nextCursor == "collection-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/collections", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/list", in: .module))

        let page = try await testClient(transport).collections.list(.full)

        #expect(page.items[0].favorited)
        #expect(page.items[0].parentCollection?.name == "Company")
        #expect(page.items[1].parentCollection == nil)
        #expect(page.items[1].archived)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/list", in: .module))

        _ = try await testClient(transport).collections.list(
            limit: 5, order: .descending(.createdAt), filter: .includeArchived)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "created_at", "order_dir": "desc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/list", in: .module))

        _ = try await testClient(transport).collections.list(after: "collection-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/collections",
            query: ["cursor": "collection-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("collections/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=collection-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await collection in testClient(transport).collections.all(limit: 2) {
            names.append(collection.name)
        }

        #expect(names == ["Engineering", "Design"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "collection-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/list", in: .module))

        let page = try await testClient(transport).collections.list(CollectionName.self)

        #expect(page.items.map(\.name) == ["Engineering", "Design"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).collections.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/collections/{collection-public-id}` answers `{"entity": Collection}`.
    /// Observed: Fixtures/collections/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/entity", in: .module))

        let collection = try await testClient(transport).collections(
            Collection.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e01")!)
        ).get(.full)

        #expect(collection.name == "Engineering")
        expectRequest(
            transport.requests.first, method: "GET",
            path: "/api/v4/acme/collections/00000000-0000-4000-8000-000000000e01", query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/collections/00000000-0000-4000-8000-000000000e09", status: 404,
                    message: nil))
        ) {
            _ = try await testClient(transport).collections(
                Collection.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e09")!)
            ).get()
        }
    }

    // MARK: - The favorited filter

    /// Spec: `GET /api/v4/{workspace-slug}/collections` takes `filter` with `exclude_archived`, `include_archived` and
    /// `favorited`.
    /// Observed: Fixtures/collections/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test(arguments: [
        (Collection.Filter.excludeArchived, "exclude_archived"), (.includeArchived, "include_archived"),
        (.favorited, "favorited"),
    ])
    func theFilterIsSentUnderItsApiName(filter: Collection.Filter, name: String) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/list", in: .module))

        _ = try await testClient(transport).collections.list(filter: filter)

        expectRequest(
            transport.requests.first,
            query: ["filter": name, "fields": fullFields]
        )
    }
}

/// A model of the tests' own: just a collection's name.
@Entity(Collection.Field.self)
private struct CollectionName {
    let id: Collection.ID
    let name: String
}
