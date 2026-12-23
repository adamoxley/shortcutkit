import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct SubscribeAgentSessionsTests {
    private let path = "/api/v4/acme/agent-sessions/subscription"

    /// Spec: `PUT /api/v4/{workspace-slug}/agent-sessions/subscription` takes a required `enabled` and answers
    /// `workspace_id`, `installation_id`, `enabled`, `enabled_at` and `enabled_after_t`, all required.
    @Test func subscribingSendsEnabledTrueAndReadsTheSubscription() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/subscription.on", in: .module))

        let subscription = try await testClient(transport).agentSessions.subscribe()

        expectRequest(transport.requests.first, method: "PUT", path: path, query: [:], json: #"{"enabled":true}"#)
        #expect(subscription.isEnabled)
        #expect(subscription.workspaceID.rawValue.uuidString == "00000000-0000-4000-8000-000000000100")
        #expect(subscription.installationID.rawValue.uuidString == "00000000-0000-4000-8000-000000000200")
        #expect(subscription.enabledAfter == 1_234_567)
        #expect(subscription.enabledAt == Date(timeIntervalSince1970: 1_794_927_600))
    }

    @Test func unsubscribingSendsEnabledFalse() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("agent-sessions/subscription.off", in: .module))

        let subscription = try await testClient(transport).agentSessions.unsubscribe()

        expectRequest(transport.requests.first, method: "PUT", path: path, json: #"{"enabled":false}"#)
        #expect(!subscription.isEnabled)
    }

    @Test func aTokenThatIsNotTheAgentsOwnIsForbidden() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"An agent installation token is required."}"#, status: 403))

        await #expect(
            throws: ShortcutError.forbidden(
                .init(
                    method: "PUT", path: path, status: 403, message: "An agent installation token is required.")
            )
        ) {
            _ = try await testClient(transport).agentSessions.subscribe()
        }
    }

    @Test func anAgentWithoutAWebhookUrlIsAValidationError() async throws {
        let message = "Configure a webhook URL and signing secret before enabling sessions."
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"\#(message)"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "PUT", path: path, status: 422, message: message))
        ) {
            _ = try await testClient(transport).agentSessions.subscribe()
        }
    }

    @Test func aWorkspaceShortcutCannotCheckIsAServerError() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Agent sessions are unavailable right now."}"#, status: 503))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).agentSessions.subscribe()
        }
    }

    @Test func aResponseWithoutTheInstallationFailsToDecode() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"enabled":true}"#))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).agentSessions.subscribe()
        }
    }
}
