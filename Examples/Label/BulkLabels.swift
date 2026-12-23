import Foundation
import ShortcutKit

/// Creates up to 100 labels in one call. The page that comes back holds every new label. A name or color outside the
/// limits throws `.validation` before anything is sent, naming the label by its place in the list, such as
/// `labels[1].name`.
func createSeveralLabels(with client: ShortcutClient) async throws -> [Label.ID] {
    let page = try await client.labels.create([
        .init(name: "Growth", color: "#6515dd"),
        .init(name: "Retention"),
    ])

    return page.items.map(\.id)
}

/// Updates up to 100 labels in one call, each with its id and the fields to change. Only the fields you set are sent.
/// The page that comes back holds the labels updated that are not archived, so one this update archives is left off it.
/// `archived: .include` puts archived ones on the page too.
func archiveAndRenameLabels(
    keeping kept: Label.ID, archiving old: Label.ID, with client: ShortcutClient
) async throws {
    _ = try await client.labels.update([
        .init(id: kept, fields: .init(name: .set("Growth and retention"))),
        .init(id: old, fields: .init(archived: .set(true))),
    ])
}

/// Deletes up to 100 labels in one call. An id that is not a label throws `.validation`, and none of them is deleted.
func deleteSeveralLabels(_ ids: [Label.ID], with client: ShortcutClient) async throws {
    try await client.labels.delete(ids)
}
