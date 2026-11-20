import Foundation
import ShortcutKit

/// Walks every label with `for try await`, which fetches a page at a time as you read. Without a shape each one is a
/// `Label.Slim`. Archived labels are left out unless you ask for them.
func printEveryLabel(with client: ShortcutClient) async throws {
    for try await label in client.labels.all() {
        print("#\(label.id)  \(label.name)")
    }
}

/// Chooses a shape, an order and whether archived labels count. `.full` returns a `Label.Full` for each, whose
/// embedded lists hold the first few epics and stories: read a list's total for the count.
func printEveryLabelWithItsUse(with client: ShortcutClient) async throws {
    let labels = client.labels.all(.full, limit: 50, order: .ascending(.name), archived: .include)

    for try await label in labels {
        print("\(label.name)  \(label.color ?? "no color")  \(label.stories.total) stories, \(label.epics.total) epics")
    }
}

/// Pages by hand. A later page takes only the cursor, because the cursor already stands for the first page's options,
/// so pass the shape the first page used.
func printLabelsAPageAtATime(with client: ShortcutClient) async throws {
    var page = try await client.labels.list(limit: 25)

    while true {
        for label in page.items {
            print("#\(label.id)  \(label.name)")
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.labels.list(after: cursor)
    }
}

/// The labels of one epic or one story are listed on `labels` of that epic or story, with the same options.
func printTheLabels(of epic: Epic.ID, and story: Story.ID, with client: ShortcutClient) async throws {
    for try await label in client.epics(epic).labels.all() {
        print("Epic: \(label.name)")
    }

    for try await label in client.stories(story).labels.all() {
        print("Story: \(label.name)")
    }
}
