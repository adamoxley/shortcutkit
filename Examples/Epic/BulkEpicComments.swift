import Foundation
import ShortcutKit

/// Deletes up to 100 comments of an epic in one call. An id that is not a comment of that epic throws `.validation`,
/// and none of them is deleted. Posting and editing several comments at once is not available yet.
func deleteSeveralComments(of epic: Epic.ID, _ ids: [Comment.ID], with client: ShortcutClient) async throws {
    try await client.epics(epic).comments.delete(ids)
}
