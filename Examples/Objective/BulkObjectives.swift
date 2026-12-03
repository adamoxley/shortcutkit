import Foundation
import ShortcutKit

/// Creates up to 100 objectives in one call. The page that comes back holds every new objective. A name outside the
/// limits throws `.validation` before anything is sent, naming the objective by its place in the list, such as
/// `objectives[1].name`.
func createSeveralObjectives(with client: ShortcutClient) async throws -> [Objective.ID] {
    let page = try await client.objectives.create([
        .init(name: "Grow the business", description: "Grow the business."),
        .init(name: "Retain customers"),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 objectives in one call, each with its id and the fields to change. Only the fields you set are sent.
/// The page that comes back holds the objectives updated that are not archived,
/// so one this update archives is left off it. `archived: .include` puts archived ones on the page too.
func archiveAndRenameObjectives(
    keeping kept: Objective.ID, archiving old: Objective.ID, with client: ShortcutClient
) async throws {
    _ = try await client.objectives.update([
        .init(id: kept, fields: .init(name: .set("Grow the business faster"))),
        .init(id: old, fields: .init(archived: .set(true))),
    ])
}

/// Deletes up to 100 objectives in one call. An id that is not an objective throws `.validation`, and none of them is
/// deleted.
func deleteSeveralObjectives(_ ids: [Objective.ID], with client: ShortcutClient) async throws {
    try await client.objectives.delete(ids)
}
