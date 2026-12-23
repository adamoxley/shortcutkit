import Foundation
import ShortcutKit

/// Walks every category with `for try await`, which fetches a page at a time as you read. Each one is a
/// `ShortcutKit.Category.Full`. Archived categories are left out unless you ask for them.
func printEveryCategory(with client: ShortcutClient) async throws {
    for try await category in client.categories.all(order: .ascending(.name), archived: .include) {
        print("\(category.name)  \(category.archived ? "archived" : "active")")

        if let color = category.color {
            print("  color \(color)")
        }
    }
}

/// The objectives in a category are listed on `objectives` of the category, and the categories of an objective on
/// `categories` of the objective.
func printTheObjectives(in category: ShortcutKit.Category.ID, with client: ShortcutClient) async throws {
    for try await objective in client.categories(category).objectives.all() {
        print(objective.name)
    }
}

/// Creates a category from one typed value. Only the name is needed. A color is `#` and six hex digits, and one that
/// isn't throws `.validation` before anything is sent.
func createACategory(with client: ShortcutClient) async throws -> ShortcutKit.Category.Full {
    try await client.categories.create(.init(name: "Growth", color: "#6515dd"))
}

/// Changes some fields and leaves the rest. Only what you set is sent. A color can be set or cleared.
func archiveACategory(_ id: ShortcutKit.Category.ID, with client: ShortcutClient) async throws {
    _ = try await client.categories(id).update(with: .init(archived: .set(true), color: .clear))
}

/// Deletes a category. A missing one throws `.notFound`.
func deleteACategory(_ id: ShortcutKit.Category.ID, with client: ShortcutClient) async throws {
    try await client.categories(id).delete()
}
