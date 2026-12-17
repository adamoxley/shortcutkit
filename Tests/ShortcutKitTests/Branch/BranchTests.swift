import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BranchTests {
    private let fullFields =
        "id,name,deleted,external_url,repository,"
        + "created_at,updated_at,uri,pull_requests,stories"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/branches` takes `limit`, `cursor`, `order_by` (`name`, `updated_at`), `order_dir`,
    /// `filter` (`exclude_deleted`, `include_deleted`) and `fields`, and answers a page of `Branch`. No field is nullable.
    /// Observed: Fixtures/branches/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/list", in: .module))

        let page = try await testClient(transport).branches.list()

        #expect(page.items.map(\.name) == ["feature/sc-1/login", "feature/sc-2/old"])
        #expect(page.nextCursor == "branch-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/branches", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/list", in: .module))

        let page = try await testClient(transport).branches.list(.full)

        #expect(page.items[0].deleted == false)
        #expect(page.items[1].deleted)
        #expect(page.items[0].externalURL == "https://git.example.test/acme/web/tree/login")
        #expect(page.items[0].repository?.name.isEmpty == false)
        #expect(page.items[0].stories.items.count == 1)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/list", in: .module))

        _ = try await testClient(transport).branches.list(limit: 5, order: .ascending(.name), deleted: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_deleted", "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/list", in: .module))

        _ = try await testClient(transport).branches.list(after: "branch-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/branches",
            query: ["cursor": "branch-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("branches/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=branch-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await branch in testClient(transport).branches.all(limit: 2) {
            names.append(branch.name)
        }

        #expect(names == ["feature/sc-1/login", "feature/sc-2/old"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "branch-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/list", in: .module))

        let page = try await testClient(transport).branches.list(BranchName.self)

        #expect(page.items.map(\.name) == ["feature/sc-1/login", "feature/sc-2/old"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).branches.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../repositories/{repository-public-id}/branches` and `.../stories/{story-public-id}/branches` take the same parameters as `GET /branches` and answer a page of `Branch`.
    /// Observed: Fixtures/branches/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aRepositorysBranchesAreListedUnderTheRepository() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/list", in: .module))

        let page = try await testClient(transport).repositories(Repository.ID(401)).branches.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/repositories/401/branches",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: as above.
    /// Observed: Fixtures/branches/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aStorysBranchesAreListedUnderTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/list", in: .module))

        let page = try await testClient(transport).stories(Story.ID(5001)).branches.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/5001/branches",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/branches/{branch-public-id}` answers `{"entity": Branch}`.
    /// Observed: Fixtures/branches/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/entity", in: .module))

        let branch = try await testClient(transport).branches(Branch.ID(411)).get(.full)

        #expect(branch.name == "feature/sc-1/login")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/branches/411", query: ["fields": fullFields])
    }

    /// Release note 2026-12-14: the API keeps branch references of removed repositories and leaves out the links that
    /// are no longer available.
    /// Observed: Fixtures/branches/entity.removed-repository.json, the entity fixture without `repository` and
    /// `external_url`, not recorded.
    @Test func aBranchFromARemovedRepositoryDecodesWithoutItsLinks() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("branches/entity.removed-repository", in: .module))

        let branch = try await testClient(transport).branches(Branch.ID(301)).get(.full)

        #expect(branch.repository == nil)
        #expect(branch.externalURL == nil)
        #expect(branch.name.isEmpty == false)
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/branches/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).branches(Branch.ID(1)).get()
        }
    }

    /// Spec: `GET /api/v4/{workspace-slug}/branches/{branch-public-id}/stories` answers a page of `Story`, ordered by `updated_at`, `position` or `created_at`, with
    /// `filter` (`exclude_archived`, `include_archived`).
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aBranchsStoriesAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).branches(Branch.ID(411)).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/branches/411/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a branch's name.
@Entity(Branch.Field.self)
private struct BranchName {
    let id: Branch.ID
    let name: String
}
