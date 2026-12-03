import Foundation
import ShortcutKit

/// Creates up to 100 categories in one call. The page that comes back holds every new category. A name or color outside
/// the limits throws `.validation` before anything is sent, naming the category by its place in the list, such as
/// `categories[1].name`.
func createSeveralCategories(with client: ShortcutClient) async throws -> [ShortcutKit.Category.ID] {
    let page = try await client.categories.create([
        .init(name: "Growth", color: "#6515dd"),
        .init(name: "Retention"),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 categories in one call, each with its id and the fields to change. Only the fields you set are
/// sent. The page that comes back holds the categories updated that are not archived,
/// so one this update archives is left off it. `archived: .include` puts archived ones on the page too.
func archiveAndRenameCategories(
    keeping kept: ShortcutKit.Category.ID, archiving old: ShortcutKit.Category.ID, with client: ShortcutClient
) async throws {
    _ = try await client.categories.update([
        .init(id: kept, fields: .init(name: .set("Growth and retention"))),
        .init(id: old, fields: .init(archived: .set(true))),
    ])
}

/// Deletes up to 100 categories in one call. An id that is not a category throws `.validation`, and none of them is
/// deleted.
func deleteSeveralCategories(_ ids: [ShortcutKit.Category.ID], with client: ShortcutClient) async throws {
    try await client.categories.delete(ids)
}
