import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkLinkedFilesTests {
    private let fullFields =
        "id,name,description,type,content_type,size,thumbnail_url,"
        + "uploader,created_at,updated_at,uri,url,mentioned_members,mentioned_teams,stories"
    private static let runbook = LinkedFile.ID(703)
    private static let guide = LinkedFile.ID(704)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/linked-files/bulk` takes `{"linked_files": [...]}` with 1 to 100 items, each
    /// the same as a single create's body. It takes `limit`, `order_by` (`updated_at`), `order_dir`, `filter` (`all`)
    /// and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/linked-files/bulk-created.json, redacted from a live response. The page holds only the linked
    /// files created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and creates
    /// none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachLinkedFileIsSentUnderLinkedFilesAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).linkedFiles.create([
            .init(
                name: "Runbook", type: "url", url: URL(string: "https://example.test/runbook")!,
                description: "How to run it."),
            .init(name: "Onboarding guide", type: "url", url: URL(string: "https://example.test/guide")!),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/linked-files/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"linked_files":[{"description":"How to run it.","name":"Runbook","type":"url",\
                "url":"https:\\/\\/example.test\\/runbook"},{"name":"Onboarding guide","type":"url",\
                "url":"https:\\/\\/example.test\\/guide"}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.runbook, Self.guide])
        #expect(page.items.map(\.name) == ["Runbook", "Onboarding guide"])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).linkedFiles.create(
            [.init(name: "Runbook", type: "url", url: URL(string: "https://example.test/runbook")!)],
            BulkLinkedFileName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Runbook", "Onboarding guide"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let files = (0..<count).map {
            LinkedFile.Create(name: "File \($0)", type: "url", url: URL(string: "https://example.test/\($0)")!)
        }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "linked_files", reason: "must be 1 to 100 linked files")], response: nil)
        ) {
            _ = try await testClient(transport).linkedFiles.create(files)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aLinkedFileOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()
        let url = URL(string: "https://example.test/x")!

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "linked_files[1].name", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).linkedFiles.create([
                .init(name: "Fine", type: "url", url: url), .init(name: "", type: "url", url: url),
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
                response: .init(method: "POST", path: "/api/v4/acme/linked-files/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).linkedFiles.create([
                .init(name: "Runbook", type: "url", url: URL(string: "https://example.test/runbook")!)
            ])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/linked-files/bulk` takes `{"linked_files": [...]}` with 1 to 100 items,
    /// each an `id` and the fields of a single update. It takes the list parameters and answers 200 with a page of the
    /// updated linked files.
    /// Observed: Fixtures/linked-files/bulk-updated.json, redacted from a live response. An id that is not a linked file
    /// answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/bulk-updated", in: .module))

        let page = try await testClient(transport).linkedFiles.update([
            .init(
                id: Self.runbook,
                fields: .init(name: .set("Runbook v2"), url: .set(URL(string: "https://example.test/runbook-v2")!))),
            .init(id: Self.guide, fields: .init(description: .set("Changed."))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/linked-files/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"linked_files":[{"id":703,"name":"Runbook v2","url":"https:\\/\\/example.test\\/runbook-v2"},\
                {"description":"Changed.","id":704}]}
                """
        )
        #expect(page.items.map(\.name) == ["Runbook v2", "Onboarding guide"])
        #expect(page.items[1].description == "Changed.")
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/bulk-updated", in: .module))

        _ = try await testClient(transport).linkedFiles.update([.init(id: Self.runbook, fields: .init())])

        expectRequest(transport.requests.first, json: #"{"linked_files":[{"id":703}]}"#)
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { LinkedFile.BulkUpdate(id: LinkedFile.ID($0 + 1), fields: LinkedFile.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "linked_files", reason: "must be 1 to 100 linked files")], response: nil)
        ) {
            _ = try await testClient(transport).linkedFiles.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "linked_files[1].name", reason: "must be 1 to 256 characters")], response: nil)
        ) {
            _ = try await testClient(transport).linkedFiles.update([
                .init(id: Self.runbook, fields: .init()), .init(id: Self.guide, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotALinkedFileMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: id=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/linked-files/bulk", status: 422,
                    message: "Invalid param: id=|999999999|"))
        ) {
            _ = try await testClient(transport).linkedFiles.update([
                .init(id: LinkedFile.ID(999_999_999), fields: .init())
            ])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/linked-files/bulk` takes `{"linked_file_ids": [...]}` with 1 to 100 ids,
    /// and answers 204.
    /// Observed: the linked files are deleted with a 204. An id that is not a linked file answers 422 and deletes none
    /// of them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderLinkedFileIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).linkedFiles.delete([Self.runbook, Self.guide])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/linked-files/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"linked_file_ids":[703,704]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "linked_file_ids", reason: "must be 1 to 100 linked files")], response: nil)
        ) {
            try await testClient(transport).linkedFiles.delete((0..<count).map { LinkedFile.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotALinkedFileMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(), reply: .json(#"{"message":"Invalid param: linked_file_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/linked-files/bulk", status: 422,
                    message: "Invalid param: linked_file_ids=|999999999|"))
        ) {
            try await testClient(transport).linkedFiles.delete([LinkedFile.ID(999_999_999)])
        }
    }
}

/// A model of the tests' own: just a linked file's name.
@Entity(LinkedFile.Field.self)
private struct BulkLinkedFileName {
    let id: LinkedFile.ID
    let name: String
}
