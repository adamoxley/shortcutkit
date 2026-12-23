import Foundation
import ShortcutKit

/// Creates up to 100 entity templates in one call. The page that comes back holds every new template. A name outside
/// the limits throws `.validation` before anything is sent, naming the template by its place in the list, such as
/// `entity_templates[1].name`.
func createSeveralTemplates(with client: ShortcutClient) async throws -> [EntityTemplate.ID] {
    let page = try await client.entityTemplates.create([
        .init(name: "Bug report", storyContents: .init(description: "Steps to reproduce.", storyType: .bug)),
        .init(name: "Chore", storyContents: .init(storyType: .chore)),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 templates in one call, each with its id and the fields to change. Only the fields you set are
/// sent.
func renameTemplates(_ ids: (EntityTemplate.ID, EntityTemplate.ID), with client: ShortcutClient) async throws {
    _ = try await client.entityTemplates.update([
        .init(id: ids.0, fields: .init(name: .set("Bug"))),
        .init(id: ids.1, fields: .init(name: .set("Chore"))),
    ])
}

/// Deletes up to 100 templates in one call. An id that is not a template throws `.validation`, and none of them is
/// deleted.
func deleteSeveralTemplates(_ ids: [EntityTemplate.ID], with client: ShortcutClient) async throws {
    try await client.entityTemplates.delete(ids)
}
