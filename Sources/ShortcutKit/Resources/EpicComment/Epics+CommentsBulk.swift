import Foundation

extension Epics.ByID.Comments {
    // MARK: - Bulk delete

    /// Deletes 1 to 100 comments of the epic in one call.
    ///
    /// An id that is not a comment of this epic throws ``ShortcutError/validation(fields:response:)``, and none of them
    /// is deleted. A count outside 1 to 100 throws the same error before anything is sent. A comment that is already
    /// deleted is accepted again.
    ///
    /// - Parameter ids: The comments to delete, from 1 to 100.
    public func delete(_ ids: [Comment.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "comment_ids", reason: "must be 1 to 100 comments")], response: nil)
        }

        try await client.perform(BulkDeleteEpicCommentsRequest(epic: epic, ids: ids))
    }
}
