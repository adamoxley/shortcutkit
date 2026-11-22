import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct DeleteIterationTests {
    /// Spec: `DELETE /api/v4/{workspace-slug}/iterations/{iteration-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingAnIterationSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).iterations(Iteration.ID(701)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/iterations/701", query: [:])
    }

    @Test func aMissingIterationMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/iterations/999", status: 404, message: nil))
        ) {
            try await testClient(transport).iterations(Iteration.ID(999)).delete()
        }
    }
}
