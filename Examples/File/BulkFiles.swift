import Foundation
import ShortcutKit

/// Deletes up to 100 files in one call. An id that is not a file throws `.validation`, and none of them is deleted.
func deleteSeveralFiles(_ ids: [File.ID], with client: ShortcutClient) async throws {
    try await client.files.delete(ids)
}
