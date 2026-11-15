import Foundation
import Testing
import Transport
import ShortcutKit

@Suite struct ShortcutClientTests {
    @Test func aRequestCarriesTheIdentitysTokenAndWorkspace() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(token: "secret-token", workspace: "acme", session: session)

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer secret-token")
        #expect(request.url?.absoluteString == "https://api.app.shortcut.com/api/v4/acme/resource")
    }

    @Test func aRootScopeRequestHasNoWorkspaceSegment() async throws {
        let session = CapturingHTTPSession()
        let client = makeClient(token: "secret-token", workspace: "acme", session: session)

        _ = try? await client.perform(GetRootResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://api.app.shortcut.com/api/v4/root-resource")
    }

    @Test func clientsWithDifferentIdentitiesSendDifferentCredentialsAndShareNothing() async throws {
        let firstSession = CapturingHTTPSession()
        let secondSession = CapturingHTTPSession()
        let first = makeClient(token: "first-token", workspace: "one", session: firstSession)
        let second = makeClient(token: "second-token", workspace: "two", session: secondSession)

        _ = try? await first.perform(GetResourceRequest())
        _ = try? await second.perform(GetResourceRequest())

        let firstRequest = try #require(firstSession.capturedRequest)
        let secondRequest = try #require(secondSession.capturedRequest)
        #expect(firstRequest.value(forHTTPHeaderField: "Authorization") == "Bearer first-token")
        #expect(secondRequest.value(forHTTPHeaderField: "Authorization") == "Bearer second-token")
        #expect(firstRequest.url?.path == "/api/v4/one/resource")
        #expect(secondRequest.url?.path == "/api/v4/two/resource")
    }

    @Test func aClientIsSendable() {
        let client = ShortcutClient(identity: Identity(token: "token", workspace: "acme"))
        let sendable: any Sendable = client

        #expect(sendable is ShortcutClient)
    }

    private func makeClient(token: String, workspace: String, session: some HTTPTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: token, workspace: workspace),
            configuration: Configuration(transport: session)
        )
    }
}
