import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct PullRequestTests {
    private let fullFields =
        "id,title,closed,draft,external_id,external_url,"
        + "branch,target_branch,repository,created_at,updated_at,uri,stories"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/pull-requests` takes `limit`, `cursor`, `order_by` (`updated_at`, `created_at`), `order_dir`,
    /// `filter` (`exclude_closed`, `include_closed`) and `fields`, and answers a page of `PullRequest`. No field is nullable. The `PullRequest` schema has a `title` and no `name`.
    /// Observed: Fixtures/pull-requests/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        let page = try await testClient(transport).pullRequests.list()

        #expect(page.items.map(\.title) == ["Add the login page", "Fix a typo"])
        #expect(page.nextCursor == "pr-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/pull-requests", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        let page = try await testClient(transport).pullRequests.list(.full)

        #expect(page.items[0].draft)
        #expect(page.items[0].closed == false)
        #expect(page.items[1].closed)
        #expect(page.items[0].externalID == "17")
        #expect(page.items[0].branch.name.isEmpty == false)
        #expect(page.items[0].targetBranch.name.isEmpty == false)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        _ = try await testClient(transport).pullRequests.list(limit: 5, order: .ascending(.createdAt), closed: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "created_at", "order_dir": "asc", "filter": "include_closed",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        _ = try await testClient(transport).pullRequests.list(after: "pr-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/pull-requests",
            query: ["cursor": "pr-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("pull-requests/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=pr-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await request in testClient(transport).pullRequests.all(limit: 2) {
            names.append(request.title)
        }

        #expect(names == ["Add the login page", "Fix a typo"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "pr-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        let page = try await testClient(transport).pullRequests.list(PullRequestName.self)

        #expect(page.items.map(\.title) == ["Add the login page", "Fix a typo"])
        expectRequest(transport.requests.first, query: ["fields": "id,title"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).pullRequests.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../repositories/{id}/pull-requests`, `.../branches/{id}/pull-requests` and `.../stories/{id}/pull-requests` take the same parameters as `GET /pull-requests` and answer a page of `PullRequest`.
    /// Observed: Fixtures/pull-requests/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aRepositorysPullRequestsAreListedUnderTheRepository() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        let page = try await testClient(transport).repositories(Repository.ID(401)).pullRequests.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/repositories/401/pull-requests",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: as above.
    /// Observed: Fixtures/pull-requests/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aBranchsPullRequestsAreListedUnderTheBranch() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        let page = try await testClient(transport).branches(Branch.ID(411)).pullRequests.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/branches/411/pull-requests",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: as above.
    /// Observed: Fixtures/pull-requests/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStorysPullRequestsAreListedUnderTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(5001)).pullRequests.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/5001/pull-requests",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/pull-requests/{pull-request-public-id}` answers `{"entity": PullRequest}`.
    /// Observed: Fixtures/pull-requests/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("pull-requests/entity", in: .module))

        let request = try await testClient(transport).pullRequests(PullRequest.ID(431)).get(.full)

        #expect(request.title == "Add the login page")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/pull-requests/431",
            query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/pull-requests/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).pullRequests(PullRequest.ID(1)).get()
        }
    }

    /// Spec: `GET /api/v4/{workspace-slug}/pull-requests/{pull-request-public-id}/stories` answers a page of `Story`, ordered by `updated_at`, `position` or `created_at`, with
    /// `filter` (`exclude_archived`, `include_archived`).
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPullRequestsStoriesAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).pullRequests(PullRequest.ID(431)).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/pull-requests/431/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a pull request's name.
@Entity(PullRequest.Field.self)
private struct PullRequestName {
    let id: PullRequest.ID
    let title: String
}
