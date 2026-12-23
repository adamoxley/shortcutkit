import Foundation
import ShortcutKit

// What the signed-in member viewed lately, newest first, as a page of items. Each item has the time it was viewed and
// the entity as its `Slim` model. The API keeps the latest 50 views, takes no `fields`, and records no view of its own.

/// Prints the latest views, with a short name for each.
func printRecentlyViewed(with client: ShortcutClient) async throws {
    let page = try await client.recentlyViewed.list(limit: 5)

    for item in page.items {
        print("\(item.lastViewedAt): \(name(of: item.entity))")
    }
}

/// Reads an entity. The switch is exhaustive, so a kind added later is a compile error here. A kind this version of the
/// SDK doesn't know is `.unknown`, and it doesn't fail the page.
func name(of entity: RecentlyViewed.Entity) -> String {
    switch entity {
    case .story(let story):
        return "Story \(story.name)"
    case .epic(let epic):
        return "Epic \(epic.name)"
    case .iteration(let iteration):
        return "Iteration \(iteration.name)"
    case .objective(let objective):
        return "Objective \(objective.name)"
    case .doc(let doc):
        guard let title = doc.title else {
            return "Doc \(doc.id)"
        }

        return "Doc \(title)"
    case .unknown(let entityType):
        return "Something new: \(entityType)"
    }
}

/// Only epics and stories, newest first. An empty list of types or a limit outside 1 to 100 throws
/// `ShortcutError.validation` before anything is sent.
func recentEpicsAndStories(with client: ShortcutClient) async throws -> [RecentlyViewed.Item] {
    try await client.recentlyViewed.list(in: [.epic, .story], limit: 20).items
}
