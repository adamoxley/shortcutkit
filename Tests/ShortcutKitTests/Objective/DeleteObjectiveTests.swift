import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct DeleteObjectiveTests {
    /// Spec: `DELETE /api/v4/{workspace-slug}/objectives/{objective-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingAnObjectiveSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).objectives(Objective.ID(901)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/objectives/901", query: [:])
    }

    @Test func aMissingObjectiveMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/objectives/999", status: 404, message: nil))
        ) {
            try await testClient(transport).objectives(Objective.ID(999)).delete()
        }
    }
}
