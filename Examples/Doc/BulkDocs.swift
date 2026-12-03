import Foundation
import ShortcutKit

/// Creates up to 100 docs in one call. The API answers with a page of the workspace's docs, not of the docs it created,
/// so nothing in the answer says which ids are the new ones. Bulk create takes no collections.
func createSeveralDocs(with client: ShortcutClient) async throws {
    _ = try await client.docs.create([
        .init(title: "Runbook", content: "# Steps", contentFormat: .markdown),
        .init(title: "Onboarding guide", content: "# Welcome", contentFormat: .markdown),
    ])
}
