import Foundation
import ShortcutKit

/// Posts a health update. Its status is one of the four the API has, and a status the SDK doesn't know yet decodes to
/// `.unknown` and is sent back unchanged, so a new value never crashes an older build.
func reportHealth(
    of id: Epic.ID,
    as status: Epic.Health.Status,
    saying text: String?,
    with client: ShortcutClient
) async throws {
    let update = try await client.epics.addHealthUpdate(
        to: id, status: status, text: text, fields: [.status, .createdAt])

    print("Posted \(update.status?.rawValue ?? "an update") at \(update.createdAt?.formatted() ?? "an unknown time").")
}

/// The most recent health update, if the epic has one.
func latestHealth(of id: Epic.ID, with client: ShortcutClient) async throws -> Epic.Health.Update? {
    try await client.epics.healthUpdates(of: id, limit: 1, order: .descending(.createdAt)).items.first
}
