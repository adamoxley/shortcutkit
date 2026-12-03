import Foundation
import ShortcutKit

/// Walks every story that has a label. Each is a `Story.Full`. Archived stories are left out unless you ask for them,
/// and the order can be `updated_at`, `position` or `created_at`.
func printStories(with label: Label.ID, with client: ShortcutClient) async throws {
    for try await story in client.labels(label).stories.all(order: .descending(.position)) {
        print(story.name)
    }
}

/// Walks every epic that has a label. Each is an `Epic.Full`. An epic can only be ordered by `updated_at`.
func printEpics(with label: Label.ID, with client: ShortcutClient) async throws {
    for try await epic in client.labels(label).epics.all(order: .ascending(.updatedAt), archived: .include) {
        print(epic.name)
    }
}
