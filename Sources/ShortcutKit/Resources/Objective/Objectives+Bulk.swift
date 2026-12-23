import Foundation

extension Objectives {
    // MARK: - Bulk create

    /// Creates several objectives in one call and returns them as ``Objective/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func create(_ objectives: [Objective.Create]) async throws -> Page<Objective.Full> {
        try await create(objectives, .full)
    }

    /// Creates 1 to 100 objectives in one call and returns them as the API answers: a page of the new objectives.
    ///
    /// The request asks for a page as large as the number of objectives, so every new objective is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a objective with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected
    /// objective is named by its place in `objectives`, such as `objectives[2].name`. When the API rejects one, it
    /// creates none.
    ///
    /// - Parameters:
    ///   - objectives: The objectives to create, from 1 to 100.
    ///   - shape: What to return for each objective.
    public func create<Model>(
        _ objectives: [Objective.Create],
        _ shape: Objective.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Objective.ID {
        let violations = Self.violations(of: objectives.map { $0.violations() }, count: objectives.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateObjectivesRequest<Model>(objectives: objectives, fields: shape.fields))
    }

    /// Creates several objectives in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ objectives: [Objective.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Objective.Field, Model.ID == Objective.ID {
        try await create(objectives, FieldShape<Model, Objective.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several objectives in one call and returns them as ``Objective/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func update(
        _ updates: [Objective.BulkUpdate],
        archived: Objective.ArchivedFilter? = nil
    ) async throws -> Page<Objective.Full> {
        try await update(updates, .full, archived: archived)
    }

    /// Updates 1 to 100 objectives in one call and returns them as the API answers: a page of the updated objectives.
    ///
    /// Only the fields set in each update are sent. The page holds the objectives updated that are not archived, as
    /// the API answers, so one this update archives is not on it. Pass `archived: .include` to have archived ones
    /// on the page too. ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside
    /// the limits a single update states, throws ``ShortcutError/validation(fields:response:)`` before anything is
    /// sent. A rejected update is named by its place in `updates`, such as `objectives[2].name`. An id that is not
    /// a objective is answered with the same error, and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each objective to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each objective.
    ///   - archived: Whether the page includes archived objectives. They are left off when `nil`.
    public func update<Model>(
        _ updates: [Objective.BulkUpdate],
        _ shape: Objective.Shape<Model>,
        archived: Objective.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Objective.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateObjectivesRequest<Model>(updates: updates, archived: archived, fields: shape.fields))
    }

    /// Updates several objectives in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Objective.BulkUpdate],
        _ model: Model.Type,
        archived: Objective.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Objective.Field, Model.ID == Objective.ID {
        try await update(updates, FieldShape<Model, Objective.Field>(model), archived: archived)
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 objectives in one call.
    ///
    /// An id that is not a objective throws ``ShortcutError/validation(fields:response:)``, and none of them is
    /// deleted. A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The objectives to delete, from 1 to 100.
    public func delete(_ ids: [Objective.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "objective_ids", reason: "must be 1 to 100 objectives")], response: nil)
        }

        try await client.perform(BulkDeleteObjectivesRequest(ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `objectives`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "objectives", reason: "must be 1 to 100 objectives")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "objectives[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
