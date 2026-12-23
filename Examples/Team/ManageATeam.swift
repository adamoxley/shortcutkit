import Foundation
import ShortcutKit

/// Gets one team. It is a `Team.Full`. A missing team throws `.notFound`.
func printATeam(_ id: Team.ID, with client: ShortcutClient) async throws {
    let team = try await client.teams(id).get()

    print("\(team.name): \(team.description)")

    if let defaultWorkflow = team.defaultWorkflow {
        print("Default workflow \(defaultWorkflow.name)")
    }
}

/// Creates a team from one typed value. A name, a mention name and at least one workflow are needed. A name or mention
/// name outside the API's limits throws `.validation` before anything is sent.
func createATeam(workflow: Workflow.ID, with client: ShortcutClient) async throws -> Team.Full {
    try await client.teams.create(
        .init(name: "Platform", mentionName: "platform", workflowIDs: [workflow], colorKey: .blue)
    )
}

/// Changes some fields and leaves the rest. Only what you set is sent. A color can be set or cleared, and members can
/// be replaced as a whole or added to and removed from.
func reorganiseATeam(_ id: Team.ID, newcomer: Member.ID, with client: ShortcutClient) async throws {
    _ = try await client.teams(id).update(
        with: .init(colorKey: .clear, memberIDs: .add([newcomer]), name: .set("Core platform"))
    )
}

/// Archives a team. The API has no delete for teams, so this is how one is retired.
func archiveATeam(_ id: Team.ID, with client: ShortcutClient) async throws {
    _ = try await client.teams(id).update(with: .init(archived: .set(true)))
}
