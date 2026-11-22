import Foundation
import ShortcutKit

// The stories in an epic are called on `client.epics(id).stories`, because the path carries the epic's id. An operation
// returns a `Story.Full`, as the API does, or your own model when you pass its type.

/// Walks every story in the epic. The pages are fetched as the loop advances. Archived stories are left out unless you
/// ask for them.
func printEveryStory(in id: Epic.ID, with client: ShortcutClient) async throws {
    for try await story in client.epics(id).stories.all() {
        print("#\(story.id)  \(story.name)")
    }
}

/// Chooses an order and whether archived stories count. Each story is a `Story.Full`. A limit outside 1 to 100 throws
/// `.validation` before anything is sent.
func printEveryStoryWithItsLabels(in id: Epic.ID, with client: ShortcutClient) async throws {
    let stories = client.epics(id).stories.all(limit: 50, order: .ascending(.position), archived: .include)

    for try await story in stories {
        print("#\(story.id)  \(story.name)  \(story.labels.items.map(\.name).joined(separator: ", "))")
    }
}

/// One page at a time. A later page takes only the cursor, because the cursor already stands for the first page's
/// options, so it takes none of them again.
func storiesOnePageAtATime(in id: Epic.ID, with client: ShortcutClient) async throws {
    var page = try await client.epics(id).stories.list(limit: 25)

    while true {
        for story in page.items {
            print("#\(story.id)  \(story.name)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.epics(id).stories.list(after: cursor)
    }
}

/// To combine an epic with other conditions, search instead. `.epic` matches the epic's name, not its id, so two epics
/// with the same name are both matched. This route is the one to use when you hold the epic's id.
func searchStoriesInAnEpic(named name: String, matching text: String, with client: ShortcutClient) async throws {
    let page = try await client.stories.search(.epic(.exactly(name)), .text(text))

    print("\(page.items.count) matching stories")
}
