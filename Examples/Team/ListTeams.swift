import Foundation
import ShortcutKit

/// Walks every team with `for try await`, which fetches a page at a time as you read. Each one is a `Team.Full`.
/// Archived teams are left out unless you ask for them.
func printEveryTeam(with client: ShortcutClient) async throws {
    for try await team in client.teams.all() {
        print("\(team.name)  \(team.appURL)")
    }
}

/// Chooses an order and whether archived teams count. Each is a `Team.Full`, whose embedded lists
/// hold the first few members and workflows: read a list's total for the count.
func printEveryTeamWithItsSize(with client: ShortcutClient) async throws {
    let teams = client.teams.all(limit: 50, order: .ascending(.name), archived: .include)

    for try await team in teams {
        print("\(team.name)  \(team.members.total) members, \(team.workflows.total) workflows")

        if let mentionName = team.mentionName {
            print("  @\(mentionName)")
        }
    }
}

/// Lists the members and the stories of one team. They take the same options as the other lists, and a member list
/// can include disabled members.
func printTheMembersAndStories(of team: Team.ID, with client: ShortcutClient) async throws {
    for try await member in client.teams(team).members.all(disabled: .include) {
        print("Member: \(member.name)")
    }

    for try await story in client.teams(team).stories.all(order: .descending(.updatedAt)) {
        print("Story: \(story.name)")
    }
}

/// The teams of an epic, an iteration, an objective or a member are listed on `teams` of that resource.
func printTheTeams(of epic: Epic.ID, and member: Member.ID, with client: ShortcutClient) async throws {
    for try await team in client.epics(epic).teams.all() {
        print("Epic team: \(team.name)")
    }

    for try await team in client.members(member).teams.all() {
        print("Member team: \(team.name)")
    }
}
