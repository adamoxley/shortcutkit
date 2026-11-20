import Foundation
import ShortcutKit

// A story's checklist items are called on `client.stories(id).checklistItems`, because every item path carries the
// story's id. An operation returns a `ChecklistItem.Slim` when no shape is given, a `ChecklistItem.Full` for `.full`, or
// your own model when you pass its type.

/// Adds an item. It takes one `ChecklistItem.Create` value, and only the description is needed. Where it goes defaults
/// to the end of the checklist.
func addItem(_ description: String, to id: Story.ID, with client: ShortcutClient) async throws -> ChecklistItem.Slim {
    try await client.stories(id).checklistItems.create(.init(description: description))
}

/// Adds an item at the top, or after another item, with `setPosition`.
func addItemFirst(_ description: String, to id: Story.ID, with client: ShortcutClient) async throws {
    _ = try await client.stories(id).checklistItems.create(.init(description: description, setPosition: .first))
}

/// Walks the story's checklist in order. The pages are fetched as the loop advances. `.full` returns a
/// `ChecklistItem.Full`, which says whether each item is done and when.
func printTheChecklist(of id: Story.ID, with client: ShortcutClient) async throws {
    for try await item in client.stories(id).checklistItems.all(.full, order: .ascending(.position)) {
        print("[\(item.completed ? "x" : " ")] \(item.description)")
    }
}

/// One page at a time, for when you decide when the next page is fetched. A later page takes only the cursor, because
/// the cursor already stands for the first page's limit and order, so pass the shape the first page used.
func checklistOnePageAtATime(of id: Story.ID, with client: ShortcutClient) async throws {
    var page = try await client.stories(id).checklistItems.list(limit: 10)

    while true {
        for item in page.items {
            print(item.description)
        }

        guard let cursor = page.nextCursor else {
            break
        }

        page = try await client.stories(id).checklistItems.list(after: cursor)
    }
}

/// One item, when you already have its id from a list. `client.stories(id).checklistItems(itemID)` names the item once,
/// as the path does. A missing item throws `.notFound`.
func showItem(_ itemID: ChecklistItem.ID, of id: Story.ID, with client: ShortcutClient) async throws {
    do {
        let item = try await client.stories(id).checklistItems(itemID).get(.full)

        print("\(item.description): \(item.completed ? "done" : "to do")")
    } catch ShortcutError.notFound {
        print("There is no such item.")
    }
}

/// Ticks an item off, and moves another to the top. Only what you set is sent.
func tickOff(_ itemID: ChecklistItem.ID, of id: Story.ID, with client: ShortcutClient) async throws {
    _ = try await client.stories(id).checklistItems(itemID).update(with: .init(completed: .set(true)))
}

func moveToTop(_ itemID: ChecklistItem.ID, of id: Story.ID, with client: ShortcutClient) async throws {
    _ = try await client.stories(id).checklistItems(itemID).update(with: .init(setPosition: .set(.first)))
}

/// Deletes an item. A missing one throws `.notFound`.
func deleteItem(_ itemID: ChecklistItem.ID, of id: Story.ID, with client: ShortcutClient) async throws {
    try await client.stories(id).checklistItems(itemID).delete()
}
