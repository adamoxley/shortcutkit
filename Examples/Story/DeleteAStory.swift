import Foundation
import ShortcutKit

/// Deletes a story. The API only deletes a story that is archived, so for any other it answers with a rejection,
/// which is `.validation`.
func deleteStory(_ id: Story.ID, with client: ShortcutClient) async throws {
    do {
        try await client.stories(id).delete()
    } catch ShortcutError.notFound {
        print("There is no such story.")
    } catch ShortcutError.validation {
        print("The story has to be archived first, or deleted with force.")
    }
}

/// Deletes a story whether or not it is archived. This cannot be undone.
func forceDeleteStory(_ id: Story.ID, with client: ShortcutClient) async throws {
    try await client.stories(id).delete(force: true)
}
