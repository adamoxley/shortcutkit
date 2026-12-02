import Foundation
import ShortcutKit

// A member's stories are listed on `client.members(id).stories`. A story counts when the member owns it. Each is a
// `Story.Full`.

/// Prints the stories a member owns, newest first. `all` reads every page, where `list` returns one page whatever its
/// size.
func printStories(ownedBy member: Member.ID, with client: ShortcutClient) async throws {
    for try await story in client.members(member).stories.all(order: .descending(.createdAt)) {
        print("\(story.id.rawValue): \(story.name)")
    }
}
