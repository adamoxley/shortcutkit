import Foundation
import ShortcutKit

// `mentionedTeams` lists the teams mentioned in an epic, an epic comment, a file, an iteration, a linked file, a
// story, a story comment or a checklist item. Each is a `Team.Full`. A comment is named by its story or epic and its
// own id: `client.stories(story).comments(comment).mentionedTeams`.

/// Prints the teams mentioned in a story, by name. `all` reads every page, where `list` returns one page whatever its
/// size.
func printMentionedTeams(in story: Story.ID, with client: ShortcutClient) async throws {
    for try await team in client.stories(story).mentionedTeams.all(order: .ascending(.name)) {
        print(team.name)

        if let mentionName = team.mentionName {
            print("  @\(mentionName)")
        }
    }
}
