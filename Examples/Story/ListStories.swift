import Foundation
import ShortcutKit

/// Walks every story with `for try await`, which fetches a page at a time as you read. Each one is a `Story.Full`.
/// Stopping early fetches no more pages than were needed.
func printEveryStory(with client: ShortcutClient) async throws {
    for try await story in client.stories.all() {
        print("#\(story.id)  \(story.name)")
    }
}

/// Chooses an order and a page size. Each story is a `Story.Full`, and a list can be ordered by
/// `updatedAt`, `createdAt` or `position`. A limit outside 1 to 100 throws `.validation` before anything is sent.
func printTheNewestStories(with client: ShortcutClient) async throws {
    for try await story in client.stories.all(limit: 50, order: .descending(.createdAt)) {
        print("#\(story.id)  \(story.name)  [\(story.storyType.rawValue), \(story.workflowState.name)]")
    }
}

/// Lists only the stories you name, including archived ones. `ids` can't be empty.
func printTheseStories(_ ids: [Story.ID], with client: ShortcutClient) async throws {
    let page = try await client.stories.list(limit: 100, archived: .include, ids: ids)

    for story in page.items {
        print("#\(story.id)  \(story.name)")
    }
}

/// Pages by hand. A page holds its items and `nextCursor` when there are more. A later page takes only the cursor,
/// because the cursor already stands for the first page's options, so it takes none of them again.
func printAPageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.stories.list(limit: 25)

    while true {
        for story in page.items {
            print("#\(story.id)  \(story.name)  \(story.checklistItems.total) checklist items")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.stories.list(after: cursor, .full)
    }
}
