import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EpicLabelUpdateTests {
    /// Spec: `PATCH /api/v4/{workspace-slug}/epics/{epic-public-id}` documents no label fields, so `Epic.Update` has
    /// none.
    /// Observed: the live API rejects `label_ids_add` and `label_ids_remove` on this endpoint as `disallowed-key`,
    /// with a 422, so an epic's labels cannot be changed through v4. The response body is not recorded.
    /// Discrepancy: none against the spec, which agrees with the API. Skipped because there is nothing to send until
    /// the API accepts the keys. When it does, add `labelIDs: CollectionMutation<Label.ID>` to `Epic.Update`, send it
    /// here, and enable this test.
    @Test(.disabled("The API rejects label_ids_add and label_ids_remove on PATCH /epics/{epic} as disallowed-key"))
    func anEpicUpdateCannotChangeLabelsYet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "PATCH", path: "/api/v4/acme/epics/101", status: 422, message: nil)
            )
        ) {
            _ = try await testClient(transport).epics(Epic.ID(101)).update(with: .init())
        }
    }
}
