import Foundation

extension Categories {
    // MARK: - Bulk create

    /// Creates several categories in one call and returns them as ``Category/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func create(_ categories: [Category.Create]) async throws -> Page<Category.Full> {
        try await create(categories, .full)
    }

    /// Creates 1 to 100 categories in one call and returns them as the API answers: a page of the new categories.
    ///
    /// The request asks for a page as large as the number of categories, so every new category is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a category with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected
    /// category is named by its place in `categories`, such as `categories[2].name`. When the API rejects one, it
    /// creates none.
    ///
    /// - Parameters:
    ///   - categories: The categories to create, from 1 to 100.
    ///   - shape: What to return for each category.
    public func create<Model>(
        _ categories: [Category.Create],
        _ shape: Category.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Category.ID {
        let violations = Self.violations(of: categories.map { $0.violations() }, count: categories.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateCategoriesRequest<Model>(categories: categories, fields: shape.fields))
    }

    /// Creates several categories in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ categories: [Category.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
        try await create(categories, FieldShape<Model, Category.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several categories in one call and returns them as ``Category/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func update(
        _ updates: [Category.BulkUpdate],
        archived: Category.ArchivedFilter? = nil
    ) async throws -> Page<Category.Full> {
        try await update(updates, .full, archived: archived)
    }

    /// Updates 1 to 100 categories in one call and returns them as the API answers: a page of the updated categories.
    ///
    /// Only the fields set in each update are sent. The page holds the categories updated that are not archived, as
    /// the API answers, so one this update archives is not on it. Pass `archived: .include` to have archived ones
    /// on the page too. ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside
    /// the limits a single update states, throws ``ShortcutError/validation(fields:response:)`` before anything is
    /// sent. A rejected update is named by its place in `updates`, such as `categories[2].name`. An id that is not
    /// a category is answered with the same error, and none of the updates is applied.
    ///
    /// ```swift
    /// let page = try await client.categories.update([
    ///     .init(id: growth, fields: .init(name: .set("Growth and retention"))),
    ///     .init(id: oldCategory, fields: .init(archived: .set(true))),
    /// ])
    /// ```
    ///
    /// - Parameters:
    ///   - updates: Each category to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each category.
    ///   - archived: Whether the page includes archived categories. They are left off when `nil`.
    public func update<Model>(
        _ updates: [Category.BulkUpdate],
        _ shape: Category.Shape<Model>,
        archived: Category.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Category.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateCategoriesRequest<Model>(updates: updates, archived: archived, fields: shape.fields))
    }

    /// Updates several categories in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Category.BulkUpdate],
        _ model: Model.Type,
        archived: Category.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
        try await update(updates, FieldShape<Model, Category.Field>(model), archived: archived)
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 categories in one call.
    ///
    /// The spec says the categories must be archived. The API deletes one that is not archived too. An id that is not a
    /// category throws ``ShortcutError/validation(fields:response:)``, and none of them is deleted. A count outside 1
    /// to 100 throws the same error before anything is sent.
    ///
    /// - Parameter ids: The categories to delete, from 1 to 100.
    public func delete(_ ids: [Category.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "category_ids", reason: "must be 1 to 100 categories")], response: nil)
        }

        try await client.perform(BulkDeleteCategoriesRequest(ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `categories`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "categories", reason: "must be 1 to 100 categories")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { .init(name: "categories[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
