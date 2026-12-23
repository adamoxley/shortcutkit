import Foundation

extension LinkedFiles {
    // MARK: - Bulk create

    /// Creates several linked files in one call and returns them as ``LinkedFile/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func create(_ linkedFiles: [LinkedFile.Create]) async throws -> Page<LinkedFile.Full> {
        try await create(linkedFiles, .full)
    }

    /// Creates 1 to 100 linked files in one call and returns them as the API answers: a page of the new linked files.
    ///
    /// The request asks for a page as large as the number of linked files, so every new linked file is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a linked file with a value outside the limits a
    /// single create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected
    /// linked file is named by its place in `linkedFiles`, such as `linked_files[2].name`. When the API rejects one, it
    /// creates none.
    ///
    /// - Parameters:
    ///   - linkedFiles: The linked files to create, from 1 to 100.
    ///   - shape: What to return for each linked file.
    public func create<Model>(
        _ linkedFiles: [LinkedFile.Create],
        _ shape: LinkedFile.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == LinkedFile.ID {
        let violations = Self.violations(of: linkedFiles.map { $0.violations() }, count: linkedFiles.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateLinkedFilesRequest<Model>(linkedFiles: linkedFiles, fields: shape.fields))
    }

    /// Creates several linked files in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ linkedFiles: [LinkedFile.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
        try await create(linkedFiles, FieldShape<Model, LinkedFile.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several linked files in one call and returns them as ``LinkedFile/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func update(_ updates: [LinkedFile.BulkUpdate]) async throws -> Page<LinkedFile.Full> {
        try await update(updates, .full)
    }

    /// Updates 1 to 100 linked files in one call and returns them as the API answers: a page of the updated linked
    /// files.
    ///
    /// Only the fields set in each update are sent. The page holds every linked file updated and ``Page/nextCursor`` is
    /// `nil`. A count outside 1 to 100, or an update with a value outside the limits a single update states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update is named by its place
    /// in `updates`, such as `linked_files[2].name`. An id that is not a linked file is answered with the same error,
    /// and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each linked file to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each linked file.
    public func update<Model>(
        _ updates: [LinkedFile.BulkUpdate],
        _ shape: LinkedFile.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == LinkedFile.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(BulkUpdateLinkedFilesRequest<Model>(updates: updates, fields: shape.fields))
    }

    /// Updates several linked files in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [LinkedFile.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
        try await update(updates, FieldShape<Model, LinkedFile.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 linked files in one call.
    ///
    /// An id that is not a linked file throws ``ShortcutError/validation(fields:response:)``, and none of them is
    /// deleted. A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The linked files to delete, from 1 to 100.
    public func delete(_ ids: [LinkedFile.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "linked_file_ids", reason: "must be 1 to 100 linked files")], response: nil)
        }

        try await client.perform(BulkDeleteLinkedFilesRequest(ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `linked_files`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "linked_files", reason: "must be 1 to 100 linked files")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "linked_files[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
