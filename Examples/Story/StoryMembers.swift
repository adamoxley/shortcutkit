import Foundation
import ShortcutKit

// A story's followers and owners are listed on `client.stories(id).followers` and `.owners`. Each is a `Member.Full`.
// The story's own `followers` and `owners` fields hold the first few only, so use these to read them all.

/// Prints every follower of a story, by name.
func printFollowers(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await follower in client.stories(story).followers.all(order: .ascending(.name)) {
        print("\(follower.name) (@\(follower.mentionName))")
    }
}

/// Prints every owner of a story, including disabled members.
func printStoryOwners(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await owner in client.stories(story).owners.all(disabled: .include) {
        print(owner.name)
    }
}
