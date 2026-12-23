import Foundation

extension Stories.ByID.ChecklistItems {
    // MARK: - Bulk create

    /// Creates several checklist items in one call and returns them as ``ChecklistItem/Full`` values. Options are as in
    /// the overload that takes a shape.
    public func create(_ checklistItems: [ChecklistItem.Create]) async throws -> Page<ChecklistItem.Full> {
        try await create(checklistItems, .full)
    }

    /// Creates 1 to 100 checklist items in one call and returns them as the API answers: a page of the new checklist
    /// items.
    ///
    /// The request asks for a page as large as the number of checklist items, so every new checklist item is on the
    /// page and ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a checklist item with a value outside the
    /// limits a single create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A
    /// rejected checklist item is named by its place in `checklistItems`, such as `checklist_items[2].name`. When the
    /// API rejects one, it creates none.
    ///
    /// - Parameters:
    ///   - checklistItems: The checklist items to create, from 1 to 100.
    ///   - shape: What to return for each checklist item.
    public func create<Model>(
        _ checklistItems: [ChecklistItem.Create],
        _ shape: ChecklistItem.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == ChecklistItem.ID {
        let violations = Self.violations(of: checklistItems.map { $0.violations() }, count: checklistItems.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateChecklistItemsRequest<Model>(story: story, checklistItems: checklistItems, fields: shape.fields))
    }

    /// Creates several checklist items in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ checklistItems: [ChecklistItem.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
        try await create(checklistItems, FieldShape<Model, ChecklistItem.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several checklist items in one call and returns them as ``ChecklistItem/Full`` values. Options are as in
    /// the overload that takes a shape.
    public func update(_ updates: [ChecklistItem.BulkUpdate]) async throws -> Page<ChecklistItem.Full> {
        try await update(updates, .full)
    }

    /// Updates 1 to 100 checklist items in one call and returns them as the API answers: a page of the updated
    /// checklist items.
    ///
    /// Only the fields set in each update are sent. The page holds every checklist item updated and ``Page/nextCursor``
    /// is `nil`. A count outside 1 to 100, or an update with a value outside the limits a single update states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update is named by its place
    /// in `updates`, such as `checklist_items[2].name`. An id that is not a checklist item is answered with the same
    /// error, and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each checklist item to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each checklist item.
    public func update<Model>(
        _ updates: [ChecklistItem.BulkUpdate],
        _ shape: ChecklistItem.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == ChecklistItem.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateChecklistItemsRequest<Model>(story: story, updates: updates, fields: shape.fields))
    }

    /// Updates several checklist items in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [ChecklistItem.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
        try await update(updates, FieldShape<Model, ChecklistItem.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 checklist items in one call.
    ///
    /// An id that is not a checklist item throws ``ShortcutError/validation(fields:response:)``, and none of them is
    /// deleted. A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The checklist items to delete, from 1 to 100.
    public func delete(_ ids: [ChecklistItem.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "checklist_item_ids", reason: "must be 1 to 100 checklist items")], response: nil)
        }

        try await client.perform(BulkDeleteChecklistItemsRequest(story: story, ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `checklist_items`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "checklist_items", reason: "must be 1 to 100 checklist items")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "checklist_items[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
