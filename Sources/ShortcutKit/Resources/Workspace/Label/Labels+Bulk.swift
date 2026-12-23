import Foundation

extension Labels {
    // MARK: - Bulk create

    /// Creates several labels in one call and returns them as ``Label/Full`` values. Options are as in the overload
    /// that takes a shape.
    public func create(_ labels: [Label.Create]) async throws -> Page<Label.Full> {
        try await create(labels, .full)
    }

    /// Creates 1 to 100 labels in one call and returns them as the API answers: a page of the new labels.
    ///
    /// The request asks for a page as large as the number of labels, so every new label is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a label with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected label
    /// is named by its place in `labels`, such as `labels[2].name`. When the API rejects one, it creates none.
    ///
    /// - Parameters:
    ///   - labels: The labels to create, from 1 to 100.
    ///   - shape: What to return for each label.
    public func create<Model>(
        _ labels: [Label.Create],
        _ shape: Label.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Label.ID {
        let violations = Self.violations(of: labels.map { $0.violations() }, count: labels.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateLabelsRequest<Model>(labels: labels, fields: shape.fields))
    }

    /// Creates several labels in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ labels: [Label.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
        try await create(labels, FieldShape<Model, Label.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several labels in one call and returns them as ``Label/Full`` values. Options are as in the overload
    /// that takes a shape.
    public func update(
        _ updates: [Label.BulkUpdate],
        archived: Label.ArchivedFilter? = nil
    ) async throws -> Page<Label.Full> {
        try await update(updates, .full, archived: archived)
    }

    /// Updates 1 to 100 labels in one call and returns them as the API answers: a page of the updated labels.
    ///
    /// Only the fields set in each update are sent. The page holds the labels updated that are not archived, as the
    /// API answers, so one this update archives is not on it. Pass `archived: .include` to have archived ones on
    /// the page too. ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside the
    /// limits a single update states, throws ``ShortcutError/validation(fields:response:)`` before anything is
    /// sent. A rejected update is named by its place in `updates`, such as `labels[2].name`. An id that is not a
    /// label is answered with the same error, and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each label to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each label.
    ///   - archived: Whether the page includes archived labels. They are left off when `nil`.
    public func update<Model>(
        _ updates: [Label.BulkUpdate],
        _ shape: Label.Shape<Model>,
        archived: Label.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Label.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateLabelsRequest<Model>(updates: updates, archived: archived, fields: shape.fields))
    }

    /// Updates several labels in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Label.BulkUpdate],
        _ model: Model.Type,
        archived: Label.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
        try await update(updates, FieldShape<Model, Label.Field>(model), archived: archived)
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 labels in one call.
    ///
    /// An id that is not a label throws ``ShortcutError/validation(fields:response:)``, and none of them is deleted. A
    /// count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The labels to delete, from 1 to 100.
    public func delete(_ ids: [Label.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "label_ids", reason: "must be 1 to 100 labels")], response: nil)
        }

        try await client.perform(BulkDeleteLabelsRequest(ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `labels`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "labels", reason: "must be 1 to 100 labels")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "labels[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
