import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct AdminTokensTests {
    private let fullFields =
        "id,description,scopes,disabled,email_address,member,last_used_at,created_at,updated_at,uri"
    private let path = "/api/v4/acme/admin/tokens"
    private static let first = WorkspaceToken.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000D0001")!)

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/admin/tokens` takes `limit`, `cursor`, `order_by` (`created_at`),
    /// `order_dir`, `filter` (`exclude_disabled`, `include_disabled`) and `fields`, and answers a page of `Token`.
    /// Observed: Fixtures/admin/tokens.list.json, redacted from a live response made without `fields`. The API also
    /// sends `expires_at`, `status` and `token_type`, which the spec declares no `Token` field for, so the SDK leaves
    /// them out.
    /// Discrepancy: those three fields. With `fields` naming the SDK's ten, the API answers only those ten, and
    /// `filter=include_disabled` adds the disabled tokens: 17 in all against 15 by default, each with `disabled: true`.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("admin/tokens.list", in: .module))

        let page = try await testClient(transport).admin.tokens.list()

        #expect(page.items.map(\.id) == [Self.first, WorkspaceToken.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000D0002")!)])
        #expect(page.items.map(\.description) == ["CI token", "Read only"])
        #expect(page.items[0].scopes == ["read", "write", "admin"])
        #expect(page.items[1].scopes == ["read"])
        #expect(page.items[0].disabled == false)
        #expect(page.items[0].emailAddress == "ada@example.com")
        #expect(page.items[0].member.name == "Ada Example")
        #expect(page.items[0].lastUsedAt != nil)
        #expect(page.nextCursor == "token-cursor-two")
        #expect(page.total == 15)
        expectRequest(transport.requests.first, method: "GET", path: path, query: ["fields": fullFields])
    }

    /// Spec: `last_used_at` and `scopes` are nullable. Observed: not seen live, because every token on the workspace had
    /// been used and had scopes.
    @Test func aTokenThatWasNeverUsedAndHasNoScopesHasNilFor() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                """
                {"current_items":1,"current_page":1,"total_items":1,"total_pages":1,"entities":[{
                "id":"00000000-0000-4000-8000-0000000d0003","description":"Legacy","scopes":null,"disabled":true,
                "email_address":"ada@example.com","last_used_at":null,"created_at":"2026-01-01T00:00:00.000Z",
                "updated_at":"2026-01-01T00:00:00.000Z",
                "uri":"https://api.app.shortcut.com/api/v4/acme/admin/tokens/00000000-0000-4000-8000-0000000d0003",
                "member":{"entity_type":"member:slim","id":"00000000-0000-4000-8000-0000000f0001",
                "name":"Ada Example","uri":"https://api.app.shortcut.com/api/v4/acme/members/00000000-0000-4000-8000-0000000f0001"}}]}
                """))

        let token = try #require(try await testClient(transport).admin.tokens.list().items.first)

        #expect(token.scopes == nil)
        #expect(token.lastUsedAt == nil)
        #expect(token.disabled)
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("admin/tokens.list", in: .module))

        _ = try await testClient(transport).admin.tokens.list(
            limit: 5, order: .descending(.createdAt), disabled: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "created_at", "order_dir": "desc", "filter": "include_disabled",
                "fields": fullFields,
            ]
        )
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("admin/tokens.list", in: .module))

        let page = try await testClient(transport).admin.tokens.list(TokenDescription.self)

        expectRequest(transport.requests.first, query: ["fields": "id,description"])
        #expect(page.items.map(\.description) == ["CI token", "Read only"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).admin.tokens.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("admin/tokens.list", in: .module))

        _ = try await testClient(transport).admin.tokens.list(after: "token-cursor-two")

        expectRequest(
            transport.requests.first, path: path, query: ["cursor": "token-cursor-two", "fields": fullFields])
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("admin/tokens.list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=token-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":15,"total_pages":8,"entities":[]}"#))

        var descriptions: [String] = []
        for try await token in testClient(transport).admin.tokens.all(limit: 2) {
            descriptions.append(token.description)
        }

        #expect(descriptions == ["CI token", "Read only"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "token-cursor-two", "fields": fullFields])
    }

    @Test func aTokenWithoutTheAdminScopeIsForbidden() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Forbidden."}"#, status: 403))

        await #expect(
            throws: ShortcutError.forbidden(
                .init(method: "GET", path: path, status: 403, message: "Forbidden."))
        ) {
            _ = try await testClient(transport).admin.tokens.list()
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/admin/tokens/{token-public-id}` takes a UUID and answers 204.
    /// Observed: a token id that does not exist answers 404 `{"message":"Resource not found."}`. A delete of a real
    /// token was not made, because it would revoke a token.
    /// Discrepancy: the 204 is from the spec only.
    @Test func theTokenIsDeletedByItsLowercaseID() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).admin.tokens(Self.first).delete()

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "\(path)/00000000-0000-4000-8000-0000000d0001",
            query: [:]
        )
    }

    @Test func deletingAMissingTokenMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Resource not found."}"#, status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "DELETE", path: "\(path)/00000000-0000-0000-0000-000000000000", status: 404,
                    message: "Resource not found."))
        ) {
            try await testClient(transport).admin.tokens(WorkspaceToken.ID(UUID(uuidString: "00000000-0000-0000-0000-000000000000")!)).delete()
        }
    }
}

/// A model of the tests' own: just a token's description.
@Entity(WorkspaceToken.Field.self)
private struct TokenDescription {
    let id: WorkspaceToken.ID
    let description: String
}
