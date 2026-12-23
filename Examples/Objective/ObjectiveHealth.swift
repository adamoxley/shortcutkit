import Foundation
import ShortcutKit

// An objective's health updates are listed and posted on `client.objectives(id).health`, and one update is read on
// `client.objectives(id).health(healthID)`. They are the same `Epic.Health` an epic has, because the API shares the
// schema. The API lists the newest first, so the latest status is the first item.

/// The objective's current health, which is its newest update, or `nil` when it has none.
func currentHealth(of objective: Objective.ID, with client: ShortcutClient) async throws -> Epic.Health.Status? {
    let page = try await client.objectives(objective).health.list(limit: 1)

    guard let latest = page.items.first else {
        return nil
    }

    return latest.status
}

/// Posts an update. The status is one of the API's four values, and the text is optional.
func postHealth(
    on objective: Objective.ID,
    status: Epic.Health.Status,
    text: String?,
    with client: ShortcutClient
) async throws -> Epic.Health.Full {
    try await client.objectives(objective).health.create(.init(status: status, text: text))
}

/// Walks every update, newest first.
func printHealthHistory(of objective: Objective.ID, with client: ShortcutClient) async throws {
    for try await update in client.objectives(objective).health.all() {
        print("\(update.createdAt.formatted(date: .abbreviated, time: .omitted))  \(update.status.rawValue)")
    }
}
