import Foundation

extension Files {
    // MARK: - Bulk delete

    /// Deletes 1 to 100 files in one call.
    ///
    /// An id that is not a file throws ``ShortcutError/validation(fields:response:)``, and none of them is deleted. A
    /// count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The files to delete, from 1 to 100.
    public func delete(_ ids: [File.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "file_ids", reason: "must be 1 to 100 files")], response: nil)
        }

        try await client.perform(BulkDeleteFilesRequest(ids: ids))
    }
}
