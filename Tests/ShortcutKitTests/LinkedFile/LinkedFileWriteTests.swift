import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct LinkedFileWriteTests {
    private let fullFields =
        "id,name,description,type,content_type,size,thumbnail_url,"
        + "uploader,created_at,updated_at,uri,url,mentioned_members,mentioned_teams,stories"
    private static let id = LinkedFile.ID(601)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/linked-files` requires `name` (1 to 256 characters), `type` (1 to 63) and
    /// `url` (http or https, at most 2,048), and takes `content_type` (at most 128), `description` (at most 512), `size`
    /// and `thumbnail_url`. It answers `{"entity": LinkedFile}`.
    /// Observed: Fixtures/linked-files/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsOnlyTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/entity", in: .module, status: 201))

        let file = try await testClient(transport).linkedFiles.create(
            .init(name: "Design brief", type: "google", url: URL(string: "https://docs.example.test/brief")!))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/linked-files",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: ##"{"name":"Design brief","type":"google","url":"https://docs.example.test/brief"}"##
        )
        #expect(file.id.rawValue == 601)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/entity", in: .module, status: 201))

        _ = try await testClient(transport).linkedFiles.create(
            .init(
                name: "Design brief", type: "google", url: URL(string: "https://docs.example.test/brief")!,
                contentType: "application/pdf", description: "The brief.", size: 2_048,
                thumbnailURL: URL(string: "https://docs.example.test/brief.png")!),
            .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: ##"{"content_type":"application/pdf","description":"The brief.","name":"Design brief","##
                + ##""size":2048,"thumbnail_url":"https://docs.example.test/brief.png","type":"google","##
                + ##""url":"https://docs.example.test/brief"}"##
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 256 characters"),
                    .init(name: "type", reason: "must be 1 to 63 characters"),
                    .init(name: "url", reason: "must be an http or https address of at most 2,048 characters"),
                    .init(name: "description", reason: "must be at most 512 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).linkedFiles.create(
                .init(
                    name: "", type: "", url: URL(string: "ftp://example.test/file")!,
                    description: String(repeating: "a", count: 513)))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/linked-files/{linked-file-public-id}` takes `description`, `name`,
    /// `thumbnail_url`, `type` and `url`, and answers `{"entity": LinkedFile}`.
    /// Observed: Fixtures/linked-files/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/entity", in: .module))

        _ = try await testClient(transport).linkedFiles(Self.id).update(
            with: .init(description: .set("Revised."), name: .set("Brief v2")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/linked-files/601",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"description":"Revised.","name":"Brief v2"}"#
        )
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/entity", in: .module))

        _ = try await testClient(transport).linkedFiles(Self.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aBadNameOrAddressIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 256 characters"),
                    .init(name: "url", reason: "must be an http or https address of at most 2,048 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).linkedFiles(Self.id).update(
                with: .init(name: .set(""), url: .set(URL(string: "file:///tmp/a")!)))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/linked-files/{linked-file-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingALinkedFileSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).linkedFiles(Self.id).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/linked-files/601", query: [:])
    }

    @Test func deletingAMissingLinkedFileMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/linked-files/1", status: 404, message: nil))
        ) {
            try await testClient(transport).linkedFiles(LinkedFile.ID(1)).delete()
        }
    }
}
