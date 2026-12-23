import Foundation
import ShortcutKit

/// Creates up to 100 linked files in one call. The page that comes back holds every new linked file. A name outside the
/// limits throws `.validation` before anything is sent, naming the linked file by its place in the list, such as
/// `linked_files[1].name`.
func createSeveralLinkedFiles(with client: ShortcutClient) async throws -> [LinkedFile.ID] {
    let page = try await client.linkedFiles.create([
        .init(name: "Runbook", type: "url", url: URL(string: "https://example.test/runbook")!),
        .init(name: "Onboarding guide", type: "url", url: URL(string: "https://example.test/guide")!),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 linked files in one call, each with its id and the fields to change. Only the fields you set are
/// sent.
func renameLinkedFiles(_ ids: (LinkedFile.ID, LinkedFile.ID), with client: ShortcutClient) async throws {
    _ = try await client.linkedFiles.update([
        .init(id: ids.0, fields: .init(name: .set("Runbook v2"))),
        .init(id: ids.1, fields: .init(description: .set("Changed."))),
    ])
}

/// Deletes up to 100 linked files in one call. An id that is not a linked file throws `.validation`, and none of them
/// is deleted.
func deleteSeveralLinkedFiles(_ ids: [LinkedFile.ID], with client: ShortcutClient) async throws {
    try await client.linkedFiles.delete(ids)
}
