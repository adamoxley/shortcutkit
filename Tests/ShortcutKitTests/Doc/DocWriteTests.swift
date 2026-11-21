import Foundation
import ShortcutKit
import Testing

@Suite struct DocWriteTests {
    private let slimFields = "id,title,archived,created_at,updated_at,uri"
    private let fullFields =
        "id,title,archived,creator,content_html,"
        + "content_markdown,created_at,updated_at,uri,collections,followers"
    private static let id = Doc.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000f01")!)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/documents` requires `title` (1 to 256 characters) and `content`, and takes
    /// `collection_ids`, `content_format` (`markdown`, `html`; the API defaults to html) and `description` (at most
    /// 1,024). It answers `{"entity": Doc}`.
    /// Observed: Fixtures/docs/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsTheTitleAndTheContent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module, status: 201))

        let doc = try await testClient(transport).docs.create(.init(title: "Runbook", content: "<p>Steps</p>"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/documents",
            query: ["fields": slimFields],
            headers: ["Content-Type": "application/json"],
            json: ##"{"content":"<p>Steps<\/p>","title":"Runbook"}"##
        )
        #expect(doc.title == "Runbook")
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module, status: 201))
        let collection = Collection.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e01")!)

        _ = try await testClient(transport).docs.create(
            .init(
                title: "Runbook", content: "# Steps", collectionIDs: [collection], contentFormat: .markdown,
                description: "How to run it."),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: ##"{"collection_ids":["00000000-0000-4000-8000-000000000e01"],"content":"# Steps","##
                + ##""content_format":"markdown","description":"How to run it.","title":"Runbook"}"##
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "title", reason: "must be 1 to 256 characters"),
                    .init(name: "description", reason: "must be at most 1,024 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).docs.create(
                .init(title: "", content: "x", description: String(repeating: "a", count: 1_025)))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/documents/{doc-public-id}` takes `content` (which replaces the existing
    /// content), `content_format` (the API defaults to markdown) and `title`, and answers `{"entity": Doc}`.
    /// Observed: Fixtures/docs/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module))

        _ = try await testClient(transport).docs(Self.id).update(
            with: .init(content: .set("# New"), contentFormat: .set(.markdown), title: .set("Runbook v2")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01",
            query: ["fields": slimFields],
            headers: ["Content-Type": "application/json"],
            json: ##"{"content":"# New","content_format":"markdown","title":"Runbook v2"}"##
        )
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module))

        _ = try await testClient(transport).docs(Self.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func anEmptyTitleIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "title", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).docs(Self.id).update(with: .init(title: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }
}
