import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct FileTests {
    private let fullFields =
        "id,name,description,content_type,size,external_id,thumbnail_url,"
        + "uploader,created_at,updated_at,uri,url,mentioned_members,mentioned_teams,stories"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/files` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `File`. `external_id` and `thumbnail_url` are nullable.
    /// Observed: Fixtures/files/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/list", in: .module))

        let page = try await testClient(transport).files.list()

        #expect(page.items.map(\.name) == ["mockup.png", "notes.txt"])
        #expect(page.nextCursor == "file-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/files", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/list", in: .module))

        let page = try await testClient(transport).files.list(.full)

        #expect(page.items[0].contentType == "image/png")
        #expect(page.items[0].size == 4_096)
        #expect(page.items[0].externalID == "ext-1")
        #expect(page.items[0].thumbnailURL?.absoluteString == "https://files.example.test/mockup-thumb.png")
        #expect(page.items[1].externalID == nil)
        #expect(page.items[1].thumbnailURL == nil)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/list", in: .module))

        _ = try await testClient(transport).files.list(limit: 5, order: .descending(.updatedAt))

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "updated_at", "order_dir": "desc", "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/list", in: .module))

        _ = try await testClient(transport).files.list(after: "file-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/files",
            query: ["cursor": "file-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("files/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=file-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await file in testClient(transport).files.all(limit: 2) {
            names.append(file.name)
        }

        #expect(names == ["mockup.png", "notes.txt"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "file-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/list", in: .module))

        let page = try await testClient(transport).files.list(FileName.self)

        #expect(page.items.map(\.name) == ["mockup.png", "notes.txt"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).files.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../stories/{story-public-id}/files` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `File`.
    /// Observed: Fixtures/files/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStorysFilesAreListedUnderTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(5001)).files.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/5001/files",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/files/{file-public-id}` answers `{"entity": File}`.
    /// Observed: Fixtures/files/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/entity", in: .module))

        let file = try await testClient(transport).files(File.ID(501)).get(.full)

        #expect(file.name == "mockup.png")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/files/501", query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/files/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).files(File.ID(1)).get()
        }
    }

    // MARK: - Stories that use a file

    /// Spec: `GET /api/v4/{workspace-slug}/files/{file-public-id}/stories` answers a page of `Story`, ordered by
    /// `updated_at`, `position` or `created_at`, with `filter` (`exclude_archived`, `include_archived`).
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aFilesStoriesAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).files(File.ID(501)).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/files/501/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/files/{file-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingAFileSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).files(File.ID(501)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/files/501", query: [:])
    }

    @Test func deletingAMissingFileMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/files/1", status: 404, message: nil))
        ) {
            try await testClient(transport).files(File.ID(1)).delete()
        }
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a file's name.
@Entity(File.Field.self)
private struct FileName {
    let id: File.ID
    let name: String
}
