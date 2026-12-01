import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct DocTests {
    private let fullFields =
        "id,title,archived,creator,content_html,"
        + "content_markdown,created_at,updated_at,uri,collections,followers"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/documents` takes `limit`, `cursor`, `order_by` (`updated_at`, `created_at`), `order_dir`,
    /// `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers a page of `Doc`. `content_html` and `content_markdown` are nullable.
    /// Observed: Fixtures/docs/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        let page = try await testClient(transport).docs.list()

        #expect(page.items.map(\.title) == ["Runbook", "Notes"])
        #expect(page.nextCursor == "doc-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/documents", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        let page = try await testClient(transport).docs.list(.full)

        #expect(page.items[0].contentMarkdown == "# Steps")
        #expect(page.items[0].contentHTML == nil)
        #expect(page.items[0].collections.items.count == 1)
        #expect(page.items[1].contentMarkdown == nil)
        #expect(page.items[1].archived)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        _ = try await testClient(transport).docs.list(limit: 5, order: .descending(.createdAt), archived: .include)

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
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        _ = try await testClient(transport).docs.list(after: "doc-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/documents",
            query: ["cursor": "doc-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("docs/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=doc-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String?] = []
        for try await doc in testClient(transport).docs.all(limit: 2) {
            names.append(doc.title)
        }

        #expect(names == ["Runbook", "Notes"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "doc-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        let page = try await testClient(transport).docs.list(DocName.self)

        #expect(page.items.map(\.title) == ["Runbook", "Notes"])
        expectRequest(transport.requests.first, query: ["fields": "id,title"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).docs.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/documents/{doc-public-id}` answers `{"entity": Doc}`.
    /// Observed: Fixtures/docs/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module))

        let doc = try await testClient(transport).docs(Self.id).get(content: .html)

        #expect(doc.title == "Runbook")
        expectRequest(
            transport.requests.first, method: "GET",
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01",
            query: ["content_format": "html", "fields": fullFields])
    }

    /// Spec: `title` of a `Doc` is a required string of 1 to 256 characters.
    /// Observed: Fixtures/docs/entity.untitled.json and list.untitled.json are redacted from live responses, in which
    /// the API sent `"title": null` for an untitled doc.
    /// Discrepancy: the API sends null for the title of an untitled doc, so `title` is optional.
    @Test func anUntitledDocHasANilTitle() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity.untitled", in: .module))

        let doc = try await testClient(transport).docs(Self.id).get(content: .html)

        #expect(doc.title == nil)
    }

    @Test func anUntitledDocDoesNotFailTheList() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list.untitled", in: .module))

        let page = try await testClient(transport).docs.list()

        #expect(page.items.map(\.title) == ["Runbook", nil])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f09", status: 404,
                    message: nil))
        ) {
            _ = try await testClient(transport).docs(Doc.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000f09")!))
                .get(content: .markdown)
        }
    }

    // MARK: - Content

    /// Spec: `GET /api/v4/{workspace-slug}/documents/{doc-public-id}` takes `content_format` (`markdown`, `html`).
    /// Without it, the response has no content. `content_html` and `content_markdown` are nullable.
    /// Observed: a live get with no `content_format` returned neither, `markdown` returned only `content_markdown` and
    /// `html` only `content_html`. Fixtures/docs/entity.json is written from the spec shape and not recorded.
    /// Discrepancy: the spec's `content_markdown` text says it is present when `content_format` is omitted, which the
    /// live API does not do. A get therefore always names a format.
    @Test func aGetCanAskForTheContentInAFormat() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module))

        let doc = try await testClient(transport).docs(Self.id).get(.full, content: .markdown)

        #expect(doc.contentMarkdown == "# Steps")
        #expect(doc.contentHTML == nil)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01",
            query: ["content_format": "markdown", "fields": fullFields]
        )
    }

    // MARK: - Collections and followers of a doc

    /// Spec: `GET .../documents/{doc-public-id}/collections` takes `order_by` (`name`, `created_at`) and `filter`
    /// (`exclude_archived`, `include_archived`, `favorited`) and answers a page of `Collection`.
    /// `GET .../documents/{doc-public-id}/followers` takes `order_by` (`name`) and `filter` (`exclude_disabled`,
    /// `include_disabled`) and answers a page of `Member`.
    /// Observed: scripted empty pages, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aDocsCollectionsAreListedUnderTheDoc() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).docs(Self.id).collections.list(limit: 5, filter: .favorited)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01/collections",
            query: ["limit": "5", "filter": "favorited", "fields": everyCollectionField]
        )
    }

    @Test func aDocsFollowersAreListedUnderTheDoc() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).docs(Self.id).followers.list(limit: 5, disabled: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01/followers",
            query: ["limit": "5", "filter": "include_disabled", "fields": everyMemberField]
        )
    }

    // MARK: - Collection membership

    /// Spec: `PUT .../documents/{doc-public-id}/collections/{collection-public-id}` adds the doc to the collection,
    /// keeping its other memberships, and answers `{"entity": Doc}`. `DELETE` on the same path removes it and answers
    /// `204` with no body. Both need write access to the doc.
    /// Observed: Fixtures/docs/entity.json for the PUT, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func addingADocToACollectionSendsAPutAndReturnsTheDoc() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module))

        let doc = try await testClient(transport).docs(Self.id).add(to: Self.collection)

        expectRequest(
            transport.requests.first,
            method: "PUT",
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01/collections/"
                + "00000000-0000-4000-8000-000000000e01",
            query: ["fields": fullFields]
        )
        #expect(doc.title == "Runbook")
    }

    @Test func removingADocFromACollectionSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).docs(Self.id).remove(from: Self.collection)

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01/collections/"
                + "00000000-0000-4000-8000-000000000e01",
            query: [:]
        )
    }

    // MARK: - Search

    /// Spec: `GET /api/v4/{workspace-slug}/documents/search` takes `query` (required unless `cursor` is sent),
    /// `archived`, `created_by_me`, `followed_by_me`, `limit`, `cursor` and `fields`, and answers a page of `Doc`.
    /// Observed: Fixtures/docs/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aSearchSendsTheQueryTheFlagsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        let page = try await testClient(transport).docs.search(
            "runbook", archived: false, createdByMe: true, followedByMe: false, limit: 5)

        #expect(page.items.map(\.title) == ["Runbook", "Notes"])
        #expect(page.nextCursor == "doc-cursor-two")
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/documents/search",
            query: [
                "query": "runbook", "limit": "5", "archived": "false", "created_by_me": "true",
                "followed_by_me": "false", "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aSearchsNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/list", in: .module))

        _ = try await testClient(transport).docs.search(after: "doc-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/documents/search",
            query: ["cursor": "doc-cursor-two", "fields": fullFields]
        )
    }

    @Test func searchAllWalksEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("docs/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=doc-cursor-two") == true }),
            reply: .json(Self.emptyPage))

        var titles: [String?] = []
        for try await doc in testClient(transport).docs.searchAll("run") {
            titles.append(doc.title)
        }

        #expect(titles == ["Runbook", "Notes"])
        expectRequest(transport.requests[1], query: ["cursor": "doc-cursor-two", "fields": fullFields])
    }

    @Test func anEmptyQueryIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "query", reason: "must not be empty")], response: nil)
        ) {
            _ = try await testClient(transport).docs.search("")
        }

        #expect(transport.requests.isEmpty)
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
    private static let id = Doc.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000f01")!)
    private static let collection = Collection.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e01")!)
}

/// A model of the tests' own: just a doc's name.
@Entity(Doc.Field.self)
private struct DocName {
    let id: Doc.ID
    let title: String?
}
