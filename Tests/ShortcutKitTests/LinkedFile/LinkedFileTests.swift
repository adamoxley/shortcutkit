import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct LinkedFileTests {
    private let fullFields =
        "id,name,description,type,content_type,size,thumbnail_url,"
        + "uploader,created_at,updated_at,uri,url,mentioned_members,mentioned_teams,stories"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/linked-files` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `LinkedFile`. `content_type`, `description`, `size` and `thumbnail_url` are nullable.
    /// Observed: Fixtures/linked-files/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/list", in: .module))

        let page = try await testClient(transport).linkedFiles.list()

        #expect(page.items.map(\.name) == ["Design brief", "Spec sheet"])
        #expect(page.nextCursor == "linked-file-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/linked-files", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/list", in: .module))

        let page = try await testClient(transport).linkedFiles.list(.full)

        #expect(page.items[0].type == "google")
        #expect(page.items[0].size == 2_048)
        #expect(page.items[0].contentType == "application/pdf")
        #expect(page.items[0].thumbnailURL?.absoluteString == "https://docs.example.test/brief.png")
        #expect(page.items[1].size == nil)
        #expect(page.items[1].description == nil)
        #expect(page.items[1].thumbnailURL == nil)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/list", in: .module))

        _ = try await testClient(transport).linkedFiles.list(limit: 5, order: .descending(.updatedAt))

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
        transport.script(.init(), reply: try .fixture("linked-files/list", in: .module))

        _ = try await testClient(transport).linkedFiles.list(after: "linked-file-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/linked-files",
            query: ["cursor": "linked-file-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("linked-files/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=linked-file-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await file in testClient(transport).linkedFiles.all(limit: 2) {
            names.append(file.name)
        }

        #expect(names == ["Design brief", "Spec sheet"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "linked-file-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/list", in: .module))

        let page = try await testClient(transport).linkedFiles.list(LinkedFileName.self)

        #expect(page.items.map(\.name) == ["Design brief", "Spec sheet"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).linkedFiles.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../stories/{story-public-id}/linked-files` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `LinkedFile`.
    /// Observed: Fixtures/linked-files/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStorysLinkedFilesAreListedUnderTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(5001)).linkedFiles.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/5001/linked-files",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/linked-files/{linked-file-public-id}` answers `{"entity": LinkedFile}`.
    /// Observed: Fixtures/linked-files/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("linked-files/entity", in: .module))

        let file = try await testClient(transport).linkedFiles(LinkedFile.ID(601)).get(.full)

        #expect(file.name == "Design brief")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/linked-files/601",
            query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/linked-files/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).linkedFiles(LinkedFile.ID(1)).get()
        }
    }

    // MARK: - Stories that use a linked file

    /// Spec: `GET /api/v4/{workspace-slug}/linked-files/{linked-file-public-id}/stories` answers a page of `Story`,
    /// ordered by `updated_at`, `position` or `created_at`, with `filter` (`exclude_archived`, `include_archived`).
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aLinkedFilesStoriesAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).linkedFiles(LinkedFile.ID(601)).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/linked-files/601/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a linked file's name.
@Entity(LinkedFile.Field.self)
private struct LinkedFileName {
    let id: LinkedFile.ID
    let name: String
}
