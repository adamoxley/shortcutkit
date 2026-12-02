import Foundation
import ShortcutKit

// The members mentioned in an epic, an epic comment, a file, an iteration, a linked file, a story, a story comment or a
// checklist item are listed on that thing's `mentionedMembers`. Each is a `Member.Full`.

/// Prints the members mentioned in a story, by name.
func printMentionedMembers(in story: Story.ID, with client: ShortcutClient) async throws {
    for try await member in client.stories(story).mentionedMembers.all(order: .ascending(.name)) {
        print("\(member.name) (@\(member.mentionName))")
    }
}

/// A comment is named by its story or epic and its own id. This collects everyone a story comment mentions. `all` reads
/// every page, where `list` returns one page whatever its size.
func mentionedInComment(
    _ comment: Comment.ID, on story: Story.ID, with client: ShortcutClient
) async throws -> [Member.Full] {
    var members: [Member.Full] = []

    for try await member in client.stories(story).comments(comment).mentionedMembers.all() {
        members.append(member)
    }

    return members
}
