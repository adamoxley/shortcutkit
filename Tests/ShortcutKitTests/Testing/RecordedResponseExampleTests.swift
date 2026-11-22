import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

/// A worked example of the recorded-response convention, using a test-only operation, so the pattern in
/// `RecordedResponses` is shown running. A real operation's test has the same shape.
@Suite struct RecordedResponseExampleTests {
    /// Spec: GET /api/v4/{workspace-slug}/resource, a test-only operation that returns `id` and `name`.
    /// Observed: Fixtures/examples/get-resource.ok.json, an invented response written for this example.
    /// Discrepancy: the response also has `archived` and a null `description`, which the spec does not mention. The
    /// extra keys are ignored, so the operation still decodes.
    @Test func getsAResourceFromARecordedResponse() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("examples/get-resource.ok", in: .module))
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        let resource = try await client.perform(GetResourceRequest())

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/resource",
            headers: ["Accept": "application/json"]
        )
        #expect(resource.id == "abc-123")
        #expect(resource.name == "Test Resource")
    }

    /// Spec: the same operation, for a resource that does not exist.
    /// Observed: no fixture, because the status carries the whole outcome.
    /// Discrepancy: none.
    @Test func aMissingResourceIsNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Resource not found"}"#, status: 404))
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/resource", status: 404, message: "Resource not found"))
        ) {
            _ = try await client.perform(GetResourceRequest())
        }
    }
}
