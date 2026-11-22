import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct DeleteStoryTests {
    /// Spec: `DELETE /api/v4/{workspace-slug}/stories/{story-public-id}` takes an optional `force` and answers `204`
    /// with no body. A story must be archived unless `force` is set.
    /// Observed: not recorded.
    /// Discrepancy: the API's behaviour for an unarchived story without `force` is unchecked.
    @Test func deletingAStorySendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories(Story.ID(5001)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/stories/5001", query: [:])
    }

    @Test func forcingAsksTheAPIToDeleteAnUnarchivedStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).stories(Story.ID(5001)).delete(force: true)

        expectRequest(
            transport.requests.first, method: "DELETE", path: "/api/v4/acme/stories/5001", query: ["force": "true"])
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/stories/999", status: 404, message: nil))
        ) {
            try await testClient(transport).stories(Story.ID(999)).delete()
        }
    }

    @Test func aStoryThatCannotBeDeletedMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "DELETE", path: "/api/v4/acme/stories/5001", status: 422, message: nil))
        ) {
            try await testClient(transport).stories(Story.ID(5001)).delete()
        }
    }
}
