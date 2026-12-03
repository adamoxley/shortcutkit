import Foundation
import ShortcutKit

/// Creates up to 100 teams in one call. The page that comes back holds every new team. A name outside the limits throws
/// `.validation` before anything is sent, naming the team by its place in the list, such as `teams[1].name`. The API has
/// no way to delete a team, and bulk delete is not available for teams, so archive one you don't want.
func createSeveralTeams(workflow: Workflow.ID, with client: ShortcutClient) async throws -> [Team.ID] {
    let page = try await client.teams.create([
        .init(name: "Platform", mentionName: "platform", workflowIDs: [workflow]),
        .init(name: "Growth", mentionName: "growth", workflowIDs: [workflow]),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 teams in one call, each with its id and the fields to change. Only the fields you set are sent. The
/// page that comes back holds the teams updated that are not archived,
/// so one this update archives is left off it. `archived: .include` puts archived ones on the page too.
func archiveAndRenameTeams(
    keeping kept: Team.ID, archiving old: Team.ID, with client: ShortcutClient
) async throws {
    _ = try await client.teams.update([
        .init(id: kept, fields: .init(name: .set("Platform and growth"))),
        .init(id: old, fields: .init(archived: .set(true))),
    ])
}
