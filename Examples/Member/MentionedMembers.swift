import Foundation
import ShortcutKit

// The members mentioned in an epic, an epic comment, a file, an iteration, a linked file, a story, a story comment or a
// checklist item are listed on that thing's `mentionedMembers`. Each is a `Member.Full`. A comment is named by its story
// or epic and its own id: `client.stories(story).comments(comment).mentionedMembers`.

/// Prints the members mentioned in a story, by name. `all` reads every page, where `list` returns one page whatever its
/// size.
func printMentionedMembers(in story: Story.ID, with client: ShortcutClient) async throws {
    for try await member in client.stories(story).mentionedMembers.all(order: .ascending(.name)) {
        print("\(member.name) (@\(member.mentionName))")
    }
}
