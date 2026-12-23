import Foundation
import ShortcutKit

/// Updates up to 100 epics in one call, each with its id and the fields to change. Only the fields you set are sent.
/// The page that comes back holds the epics updated that are not archived, so one this update archives is left off it.
/// `archived: .include` puts archived ones on the page too.
func archiveAndRenameEpics(
    keeping kept: Epic.ID, archiving old: Epic.ID, with client: ShortcutClient
) async throws {
    _ = try await client.epics.update([
        .init(id: kept, fields: .init(name: .set("Launch the new onboarding"))),
        .init(id: old, fields: .init(archived: .set(true))),
    ])
}

/// Deletes up to 100 epics in one call. An epic has to be archived first, or the API refuses and none is deleted. Pass
/// `force: true` to delete epics that are not archived. An id that is not an epic throws `.validation`, and none of
/// them is deleted.
func deleteSeveralEpics(_ ids: [Epic.ID], with client: ShortcutClient) async throws {
    try await client.epics.delete(ids, force: true)
}
