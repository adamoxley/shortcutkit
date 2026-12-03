import Foundation

extension CustomFields {
    // MARK: - Bulk update

    /// Updates several custom fields in one call and returns them as ``CustomField/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func update(_ updates: [CustomField.BulkUpdate]) async throws -> Page<CustomField.Full> {
        try await update(updates, .full)
    }

    /// Updates 1 to 100 custom fields in one call and returns them as the API answers: a page of the updated custom
    /// fields.
    ///
    /// Only the fields set in each update are sent. The page holds every custom field updated, disabled ones included,
    /// and ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside the limits a single
    /// update states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update
    /// is named by its place in `updates`, such as `custom_fields[2].name`. An id that is not a custom field is
    /// answered with the same error, and so is a new name or description for a custom field Shortcut defines. None of
    /// the updates is applied.
    ///
    /// ```swift
    /// let page = try await client.customFields.update([
    ///     .init(id: priority, fields: .init(enabled: .set(false))),
    ///     .init(id: severity, fields: .init(enabled: .set(true))),
    /// ])
    /// ```
    ///
    /// - Parameters:
    ///   - updates: Each custom field to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each custom field.
    public func update<Model>(
        _ updates: [CustomField.BulkUpdate],
        _ shape: CustomField.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == CustomField.ID {
        guard (1...100).contains(updates.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "custom_fields", reason: "must be 1 to 100 custom fields")], response: nil)
        }

        let violations = updates.enumerated().flatMap { index, update in
            update.fields.violations().map {
                ShortcutError.Field(name: "custom_fields[\(index)].\($0.name)", reason: $0.reason)
            }
        }

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(BulkUpdateCustomFieldsRequest<Model>(updates: updates, fields: shape.fields))
    }

    /// Updates several custom fields in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [CustomField.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == CustomField.Field, Model.ID == CustomField.ID {
        try await update(updates, FieldShape<Model, CustomField.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 custom fields in one call.
    ///
    /// An id that is not a custom field throws ``ShortcutError/validation(fields:response:)``, and none of them is
    /// deleted. A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameter ids: The custom fields to delete, from 1 to 100.
    public func delete(_ ids: [CustomField.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "custom_field_ids", reason: "must be 1 to 100 custom fields")], response: nil)
        }

        try await client.perform(BulkDeleteCustomFieldsRequest(ids: ids))
    }
}
