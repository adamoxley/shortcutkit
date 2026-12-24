import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct DocWriteTests {
    private let fullFields =
        "id,title,archived,creator,content_html,"
        + "content_markdown,created_at,updated_at,uri,collections,followers"
    private static let id = Doc.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000f01")!)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/documents` requires `title` (1 to 256 characters) and `content`, and takes
    /// `collection_ids`, `content_format` (`markdown`, `html`; the API defaults to html) and `description` (at most
    /// 1,024). It answers `{"entity": Doc}`.
    /// Observed: Fixtures/docs/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: the API answers 400 to a null `title`, so `title` stays a required string on create.
    @Test func aCreateSendsTheTitleAndTheContent() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module, status: 201))

        let doc = try await testClient(transport).docs.create(.init(title: "Runbook", content: "<p>Steps</p>"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/documents",
            query: ["fields": fullFields],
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
    /// Discrepancy: the API answers 400 to a null `title`, so a title can be changed but not cleared.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("docs/entity", in: .module))

        _ = try await testClient(transport).docs(Self.id).update(
            with: .init(content: .set("# New"), contentFormat: .set(.markdown), title: .set("Runbook v2")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/documents/00000000-0000-4000-8000-000000000f01",
            query: ["fields": fullFields],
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

    /// Spec: `title` is a string of 1 to 256 characters, and the SDK has no way to send null for it.
    /// Observed against a live workspace: `PATCH` and `POST` with `{"title": null}` both answer 400 "The request
    /// included invalid or missing parameters", with `errors.title` saying null is not a string.
    /// Discrepancy: none. Reads can return a null title because a doc made in the web app starts untitled, but writes
    /// need a title and nothing can clear one, which the Shortcut API team confirmed is intended.
    @Test func aNullTitleTheAPIRejectsIsAValidationError() async throws {
        let transport = MockTransport()
        let body =
            ##"{"message":"The request included invalid or missing parameters.","errors":{"title":["not",["instance?","class java.lang.String",null]]}}"##
        transport.script(.init(), reply: .json(body, status: 400))

        do {
            _ = try await testClient(transport).docs(Self.id).update(with: .init(title: .set("Runbook v2")))
            Issue.record("Expected the update to throw")
        } catch ShortcutError.validation(let fields, let response) {
            #expect(fields == [.init(name: "title", reason: "instance?")])
            #expect(response?.status == 400)
            #expect(response?.message == "The request included invalid or missing parameters.")
        }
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
