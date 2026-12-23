import Foundation
import ShortcutKit

// A story's own `externalLinks` holds ten entries at most. The list on `client.stories(id).externalLinks` reads every
// one.

/// Prints every external link on a story, in address order.
func printExternalLinks(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await link in client.stories(story).externalLinks.all(order: .ascending(.value)) {
        print(link.value)
    }
}
