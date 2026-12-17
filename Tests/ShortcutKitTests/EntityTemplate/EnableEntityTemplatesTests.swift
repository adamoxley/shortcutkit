import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EnableEntityTemplatesTests {
    /// Spec: `PUT /api/v4/{workspace-slug}/entity-templates/enabled` takes no body and answers 204.
    @Test func enablingSendsAPutWithNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).entityTemplates.enable()

        expectRequest(transport.requests.first, method: "PUT", path: "/api/v4/acme/entity-templates/enabled", query: [:])
        #expect(transport.requests.first?.httpBody == nil)
    }

    /// Spec: `DELETE /api/v4/{workspace-slug}/entity-templates/enabled` takes no body and answers 204.
    @Test func disablingSendsADeleteWithNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).entityTemplates.disable()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/entity-templates/enabled", query: [:])
    }

    @Test func aMemberWhoMayNotChangeFeaturesMapsToForbidden() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Admins only"}"#, status: 403))

        await #expect(throws: ShortcutError.self) {
            try await testClient(transport).entityTemplates.enable()
        }
    }
}
