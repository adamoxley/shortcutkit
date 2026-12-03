import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkDocsTests {
    private let fullFields =
        "id,title,archived,creator,content_html,"
        + "content_markdown,created_at,updated_at,uri,collections,followers"

    /// Spec: `POST /api/v4/{workspace-slug}/documents/bulk` takes `{"documents": [...]}` with 1 to 100 items, each a
    /// `title` (1 to 256 characters) and `content`, and optionally `content_format` and `description` (at most 1,024). It
    /// takes `limit` (1 to 100), `order_by`, `order_dir`, `filter` and `fields`, and answers 201 with a page of the
    /// created docs.
    /// Observed: Fixtures/docs/bulk-created.json, redacted from a live response. The page is of the workspace's docs,
    /// not of the docs created: `total_items` is the count of every doc, 10 come back unless `limit` says otherwise, and
    /// `next_page_url` is `GET /documents?cursor=`. An invalid item answers 400 and creates none, and `collection_ids`
    /// in an item answers 400 `disallowed-key`.
    /// Discrepancy: the answer is not the created docs, and the single create takes `collection_ids` where the bulk
    /// create does not. Validated against the live API.
    @Test func eachDocIsSentUnderDocumentsAndTheAPIsPageComesBack() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).docs.create([
            .init(title: "Runbook", content: "# Steps", contentFormat: .markdown, description: "How to run it."),
            .init(title: "Onboarding guide", content: "<p>Welcome</p>"),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/documents/bulk",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"documents":[{"content":"# Steps","content_format":"markdown","description":"How to run it.",\
                "title":"Runbook"},{"content":"<p>Welcome<\\/p>","title":"Onboarding guide"}]}
                """
        )
        #expect(page.items.map(\.title) == ["Runbook", "Onboarding guide"])
        #expect(page.items[0].creator.name == "Ada Example")
        #expect(page.total == 15)
        #expect(page.nextCursor == "docs-cursor-two")
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).docs.create(
            [.init(title: "Runbook", content: "x")], BulkDocTitle.self)

        expectRequest(
            transport.requests.first,
            query: ["fields": "id,title"])
        #expect(page.items.map(\.title) == ["Runbook", "Onboarding guide"])
    }

    @Test(arguments: [0, 101])
    func aCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let docs = (0..<count).map { Doc.Create(title: "Doc \($0)", content: "x") }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "documents", reason: "must be 1 to 100 docs")], response: nil)
        ) {
            _ = try await testClient(transport).docs.create(docs)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aHundredDocsAreAccepted() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/bulk-created", in: .module, status: 201))

        _ = try await testClient(transport).docs.create((0..<100).map { Doc.Create(title: "Doc \($0)", content: "x") })

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields])
    }

    @Test func aDocOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "documents[1].title", reason: "must be 1 to 256 characters"),
                    .init(name: "documents[2].description", reason: "must be at most 1,024 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).docs.create([
                .init(title: "Fine", content: "x"), .init(title: "", content: "x"),
                .init(title: "Long", content: "x", description: String(repeating: "d", count: 1_025)),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aDocWithCollectionsIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()
        let collection = Collection.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000b01")!)

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "documents[0].collection_ids", reason: "can't be set when creating several docs")],
                response: nil)
        ) {
            _ = try await testClient(transport).docs.create([
                .init(title: "Runbook", content: "x", collectionIDs: [collection])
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
                response: .init(method: "POST", path: "/api/v4/acme/documents/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).docs.create([.init(title: "Runbook", content: "x")])
        }
    }
}

/// A model of the tests' own: just a doc's title.
@Entity(Doc.Field.self)
private struct BulkDocTitle {
    let id: Doc.ID
    let title: String?
}
