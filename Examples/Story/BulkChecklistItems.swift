import Foundation
import ShortcutKit

/// Adds up to 100 checklist items to a story in one call. The page that comes back holds every new item. A description
/// outside the limits throws `.validation` before anything is sent, naming the item by its place in the list, such as
/// `checklist_items[1].description`.
func addChecklistItems(to story: Story.ID, with client: ShortcutClient) async throws {
    _ = try await client.stories(story).checklistItems.create([
        .init(description: "Write the tests"),
        .init(description: "Ship it"),
    ])
}

/// Changes up to 100 checklist items of a story in one call, each with its id and the fields to change. An id that is
/// not an item of that story throws `.validation`, and none of them is changed.
func tickOff(
    in story: Story.ID, _ ids: (ChecklistItem.ID, ChecklistItem.ID), with client: ShortcutClient
) async throws {
    _ = try await client.stories(story).checklistItems.update([
        .init(id: ids.0, fields: .init(completed: .set(true))),
        .init(id: ids.1, fields: .init(completed: .set(true))),
    ])
}

/// Deletes up to 100 checklist items of a story in one call. An id that is not an item of that story throws
/// `.validation`, and none of them is deleted.
func deleteSeveralChecklistItems(
    of story: Story.ID, _ ids: [ChecklistItem.ID], with client: ShortcutClient
) async throws {
    try await client.stories(story).checklistItems.delete(ids)
}
