import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct RepositoryTests {
    private let fullFields =
        "id,name,full_name,external_url,created_at,"
        + "updated_at,uri,branches,commits,pull_requests"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/repositories` takes `limit`, `cursor`, `order_by` (`name`, `updated_at`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `Repository`. No field is nullable.
    /// Observed: Fixtures/repositories/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("repositories/list", in: .module))

        let page = try await testClient(transport).repositories.list()

        #expect(page.items.map(\.name) == ["web", "api"])
        #expect(page.nextCursor == "repo-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/repositories", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("repositories/list", in: .module))

        let page = try await testClient(transport).repositories.list(.full)

        #expect(page.items[0].fullName == "acme/web")
        #expect(page.items[0].externalURL == "https://git.example.test/acme/web")
        #expect(page.items[0].branches.items.count == 1)
        #expect(page.items[0].pullRequests.items.count == 1)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("repositories/list", in: .module))

        _ = try await testClient(transport).repositories.list(limit: 5, order: .ascending(.name))

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("repositories/list", in: .module))

        _ = try await testClient(transport).repositories.list(after: "repo-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/repositories",
            query: ["cursor": "repo-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("repositories/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=repo-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await repository in testClient(transport).repositories.all(limit: 2) {
            names.append(repository.name)
        }

        #expect(names == ["web", "api"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "repo-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("repositories/list", in: .module))

        let page = try await testClient(transport).repositories.list(RepositoryName.self)

        #expect(page.items.map(\.name) == ["web", "api"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).repositories.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/repositories/{repository-public-id}` answers `{"entity": Repository}`.
    /// Observed: Fixtures/repositories/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("repositories/entity", in: .module))

        let repository = try await testClient(transport).repositories(Repository.ID(401)).get(.full)

        #expect(repository.name == "web")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/repositories/401",
            query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/repositories/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).repositories(Repository.ID(1)).get()
        }
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a repository's name.
@Entity(Repository.Field.self)
private struct RepositoryName {
    let id: Repository.ID
    let name: String
}
