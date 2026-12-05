import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct WhoamiTests {
    private static let token = "11111111-2222-3333-4444-555555555555"

    /// Spec: `GET /api/v4/whoami` takes no parameters and answers `{"entity": {...}}` with `authorization`, `member`
    /// and `workspace`.
    /// Observed: Fixtures/whoami/ok.json, written from the spec shape and not recorded.
    /// Discrepancy: none. Validated against the live API. The scopes are `read`, `write` and `admin`.
    @Test func theMemberTheWorkspaceIncludingItsSlugAndTheScopesDecode() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("whoami/ok", in: .module))

        let whoami = try await testClient(transport).whoami()

        #expect(whoami.member?.id == Member.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000001")!))
        #expect(whoami.member?.name == "Ada Example")
        #expect(whoami.member?.mentionName == "ada")
        #expect(whoami.member?.emailAddress == nil)
        #expect(whoami.member?.role == .admin)
        #expect(whoami.workspace?.slug == "acme")
        #expect(whoami.workspace?.name == "Acme")
        #expect(whoami.workspace?.appURL?.absoluteString == "https://app.shortcut.com/acme")
        #expect(whoami.workspace?.id?.rawValue == UUID(uuidString: "00000000-0000-4000-8000-0000000000c1"))
        #expect(whoami.scopes == ["read", "write"])
    }

    /// Spec: `default_workflow` is a `WorkflowSlim` and `default_workflow_state` a `WorkflowStateSlim`, and neither is
    /// required.
    /// Observed: Fixtures/whoami/ok.json, written from the spec shape. A live `GET /whoami` on a workspace with one
    /// workflow answered both, with the same keys and none null.
    /// Discrepancy: none.
    @Test func theDefaultWorkflowAndItsDefaultStateDecode() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("whoami/ok", in: .module))

        let whoami = try await testClient(transport).whoami()

        #expect(whoami.defaultWorkflow?.id == Workflow.ID(6100))
        #expect(whoami.defaultWorkflow?.name == "Standard")
        #expect(whoami.defaultWorkflow?.uri.absoluteString == "https://api.app.shortcut.com/api/v4/acme/workflows/6100")
        #expect(whoami.defaultWorkflowState?.id == WorkflowState.ID(6101))
        #expect(whoami.defaultWorkflowState?.name == "To Do")
        #expect(whoami.defaultWorkflowState?.workflowName == "Standard")
    }

    @Test func theRequestHasNoWorkspaceSegmentAndNoQuery() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("whoami/ok", in: .module))

        _ = try await testClient(transport, workspace: "acme").whoami()

        expectRequest(transport.requests.first, method: "GET", path: "/api/v4/whoami", query: [:])
    }

    @Test func twoCallsSendTwoRequests() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("whoami/ok", in: .module))
        let client = testClient(transport)

        _ = try await client.whoami()
        _ = try await client.whoami()

        #expect(transport.requests.count == 2)
    }

    /// Spec: declares no 401 for this endpoint.
    /// Observed: a live request with a made-up token returned a 401 whose body has a top-level `message`. The fixture
    /// uses that message.
    /// Discrepancy: the spec declares none, and what a wrong token on a real workspace returns is not confirmed.
    @Test func aRejectedTokenIsUnauthorizedAndNamesTheIdentityWithoutTheToken() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("whoami/unauthorized.401", in: .module, status: 401))
        let client = testClient(transport)

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await client.whoami()
        }

        guard case .unauthorized(let identity, let response)? = error else {
            Issue.record("Expected unauthorized, got \(String(describing: error))")
            return
        }

        #expect(identity == client.identity.id)
        #expect(response.status == 401)
        #expect(response.message == "Sorry, the organization context for this request is missing.")
        #expect(!"\(String(describing: error))".contains(Self.token))
    }

    /// Spec: declares no 403 for this endpoint.
    /// Observed: none yet. The fixture's message is invented, to show a forbidden workspace is not a rejected token.
    /// Discrepancy: the spec declares none, and no live 403 has been recorded.
    @Test func aValidTokenThatIsNotPermittedIsForbidden() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("whoami/forbidden.403", in: .module, status: 403))

        await #expect(
            throws: ShortcutError.forbidden(
                .init(
                    method: "GET", path: "/api/v4/whoami", status: 403,
                    message: "This token is not permitted to use this workspace.")
            )
        ) {
            _ = try await testClient(transport).whoami()
        }
    }

    @Test func aResponseWithoutAnEntityIsADecodingError() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"member":{}}"#))

        let error = await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).whoami()
        }

        guard case .decoding? = error else {
            Issue.record("Expected a decoding error, got \(String(describing: error))")
            return
        }
    }

    @Test func aMissingMemberOrWorkspaceReadsAsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{"entity_type":"whoami"}}"#))

        let whoami = try await testClient(transport).whoami()

        #expect(whoami.member == nil)
        #expect(whoami.workspace == nil)
        #expect(whoami.scopes == nil)
    }

    @Test func aMissingDefaultWorkflowReadsAsNilAndTheRestStillDecodes() async throws {
        let transport = MockTransport()
        let body = #"{"entity":{"entity_type":"whoami","authorization":{"scopes":["read"]},"default_workflow":null}}"#
        transport.script(.init(), reply: .json(body))

        let whoami = try await testClient(transport).whoami()

        #expect(whoami.defaultWorkflow == nil)
        #expect(whoami.defaultWorkflowState == nil)
        #expect(whoami.scopes == ["read"])
    }
}
