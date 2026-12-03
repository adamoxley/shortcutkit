import Foundation
import ShortcutKit

/// Updates up to 100 custom fields in one call, each with its id and the fields to change. Only the fields you set are
/// sent. The page that comes back holds every custom field updated, disabled ones included. A name or description for a
/// custom field Shortcut defines is refused, and then none of the updates is applied.
func disableAndEnableCustomFields(
    disabling old: CustomField.ID, enabling new: CustomField.ID, with client: ShortcutClient
) async throws {
    _ = try await client.customFields.update([
        .init(id: old, fields: .init(enabled: .set(false))),
        .init(id: new, fields: .init(enabled: .set(true))),
    ])
}

/// Deletes up to 100 custom fields in one call. An id that is not a custom field throws `.validation`, and none of them
/// is deleted.
func deleteSeveralCustomFields(_ ids: [CustomField.ID], with client: ShortcutClient) async throws {
    try await client.customFields.delete(ids)
}
