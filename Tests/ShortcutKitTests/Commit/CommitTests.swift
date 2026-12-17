import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CommitTests {
    private let fullFields =
        "id,message,hash,author,external_url,"
        + "repository,timestamp,created_at,updated_at,uri,stories"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/commits` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `Commit`. `updated_at` is nullable.
    /// Observed: Fixtures/commits/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/list", in: .module))

        let page = try await testClient(transport).commits.list()

        #expect(page.items.map(\.message) == ["Add the login page", "Fix a typo"])
        #expect(page.nextCursor == "commit-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/commits", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/list", in: .module))

        let page = try await testClient(transport).commits.list(.full)

        #expect(page.items[0].hash == "a1b2c3d")
        #expect(page.items[0].author != nil)
        #expect(page.items[1].author == nil)
        #expect(page.items[1].updatedAt == nil)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/list", in: .module))

        _ = try await testClient(transport).commits.list(limit: 5, order: .descending(.updatedAt))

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
        transport.script(.init(), reply: try .fixture("commits/list", in: .module))

        _ = try await testClient(transport).commits.list(after: "commit-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/commits",
            query: ["cursor": "commit-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("commits/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=commit-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await commit in testClient(transport).commits.all(limit: 2) {
            names.append(commit.message)
        }

        #expect(names == ["Add the login page", "Fix a typo"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "commit-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/list", in: .module))

        let page = try await testClient(transport).commits.list(CommitName.self)

        #expect(page.items.map(\.message) == ["Add the login page", "Fix a typo"])
        expectRequest(transport.requests.first, query: ["fields": "id,message"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).commits.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../repositories/{repository-public-id}/commits` and `.../stories/{story-public-id}/commits` take the same parameters as `GET /commits` and answer a page of `Commit`.
    /// Observed: Fixtures/commits/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aRepositorysCommitsAreListedUnderTheRepository() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/list", in: .module))

        let page = try await testClient(transport).repositories(Repository.ID(401)).commits.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/repositories/401/commits",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: as above.
    /// Observed: Fixtures/commits/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStorysCommitsAreListedUnderTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(5001)).commits.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/5001/commits",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/commits/{commit-public-id}` answers `{"entity": Commit}`.
    /// Observed: Fixtures/commits/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/entity", in: .module))

        let commit = try await testClient(transport).commits(Commit.ID(421)).get(.full)

        #expect(commit.message == "Add the login page")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/commits/421", query: ["fields": fullFields])
    }

    /// Release note 2026-12-14: the API keeps commits from removed repositories and leaves out the links that are no
    /// longer available.
    /// Observed: Fixtures/commits/entity.removed-repository.json, the entity fixture without `repository` and
    /// `external_url`, not recorded.
    @Test func aCommitFromARemovedRepositoryDecodesWithoutItsLinks() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("commits/entity.removed-repository", in: .module))

        let commit = try await testClient(transport).commits(Commit.ID(421)).get(.full)

        #expect(commit.repository == nil)
        #expect(commit.externalURL == nil)
        #expect(commit.hash.isEmpty == false)
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/commits/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).commits(Commit.ID(1)).get()
        }
    }

    /// Spec: `GET /api/v4/{workspace-slug}/commits/{commit-public-id}/stories` answers a page of `Story`, ordered by `updated_at`, `position` or `created_at`, with
    /// `filter` (`exclude_archived`, `include_archived`).
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCommitsStoriesAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).commits(Commit.ID(421)).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/commits/421/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a commit's name.
@Entity(Commit.Field.self)
private struct CommitName {
    let id: Commit.ID
    let message: String
}
