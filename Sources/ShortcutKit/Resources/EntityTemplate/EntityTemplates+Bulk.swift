import Foundation

extension EntityTemplates {
    // MARK: - Bulk create

    /// Creates several entity templates in one call and returns them as ``EntityTemplate/Full`` values. Options are as
    /// in the overload that takes a shape.
    public func create(_ templates: [EntityTemplate.Create]) async throws -> Page<EntityTemplate.Full> {
        try await create(templates, .full)
    }

    /// Creates 1 to 100 entity templates in one call and returns them as the API answers: a page of the new templates.
    ///
    /// The request asks for a page as large as the number of templates, so every new template is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a template with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected
    /// template is named by its place in `templates`, such as `entity_templates[2].name`. When the API rejects one, it
    /// creates none.
    ///
    /// - Parameters:
    ///   - templates: The templates to create, from 1 to 100.
    ///   - shape: What to return for each template.
    public func create<Model>(
        _ templates: [EntityTemplate.Create],
        _ shape: EntityTemplate.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == EntityTemplate.ID {
        let violations = Self.violations(of: templates.map { $0.violations() }, count: templates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateEntityTemplatesRequest<Model>(templates: templates, fields: shape.fields))
    }

    /// Creates several entity templates in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ templates: [EntityTemplate.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
        try await create(templates, FieldShape<Model, EntityTemplate.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several entity templates in one call and returns them as ``EntityTemplate/Full`` values. Options are as
    /// in the overload that takes a shape.
    public func update(_ updates: [EntityTemplate.BulkUpdate]) async throws -> Page<EntityTemplate.Full> {
        try await update(updates, .full)
    }

    /// Updates 1 to 100 entity templates in one call and returns them as the API answers: a page of the updated
    /// templates.
    ///
    /// Only the fields set in each update are sent. The page holds every template updated, and ``Page/nextCursor`` is
    /// `nil`. A count outside 1 to 100, or an update with a value outside the limits a single update states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update is named by its place
    /// in `updates`, such as `entity_templates[2].name`. An id that is not a template is answered with the same error.
    /// None of the updates is applied.
    ///
    /// ```swift
    /// let page = try await client.entityTemplates.update([
    ///     .init(id: bugReport, fields: .init(name: .set("Bug"))),
    ///     .init(id: feature, fields: .init(name: .set("Feature"))),
    /// ])
    /// ```
    ///
    /// - Parameters:
    ///   - updates: Each template to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each template.
    public func update<Model>(
        _ updates: [EntityTemplate.BulkUpdate],
        _ shape: EntityTemplate.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == EntityTemplate.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(BulkUpdateEntityTemplatesRequest<Model>(updates: updates, fields: shape.fields))
    }

    /// Updates several entity templates in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [EntityTemplate.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
        try await update(updates, FieldShape<Model, EntityTemplate.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 entity templates in one call.
    ///
    /// An id that is not a template throws ``ShortcutError/validation(fields:response:)``, and none of them is deleted.
    /// A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameter ids: The templates to delete, from 1 to 100.
    public func delete(_ ids: [EntityTemplate.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "entity_template_ids", reason: "must be 1 to 100 entity templates")], response: nil
            )
        }

        try await client.perform(BulkDeleteEntityTemplatesRequest(ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `entity_templates`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "entity_templates", reason: "must be 1 to 100 entity templates")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "entity_templates[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
