import Foundation

extension Iterations {
    // MARK: - Bulk create

    /// Creates several iterations in one call and returns them as ``Iteration/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func create(_ iterations: [Iteration.Create]) async throws -> Page<Iteration.Full> {
        try await create(iterations, .full)
    }

    /// Creates 1 to 100 iterations in one call and returns them as the API answers: a page of the new iterations.
    ///
    /// The request asks for a page as large as the number of iterations, so every new iteration is on the page and
    /// ``Page/nextCursor`` is `nil`. The page is in the order the API lists iterations, newest first, not in the order
    /// sent.
    ///
    /// A count outside 1 to 100, or an iteration with a value outside the limits a single create states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected iteration is named by its
    /// place in `iterations`, such as `iterations[2].name`. When the API rejects one, it creates none.
    ///
    /// - Parameters:
    ///   - iterations: The iterations to create, from 1 to 100.
    ///   - shape: What to return for each iteration.
    public func create<Model>(
        _ iterations: [Iteration.Create],
        _ shape: Iteration.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Iteration.ID {
        let violations = Self.violations(of: iterations.map { $0.violations() }, count: iterations.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateIterationsRequest<Model>(iterations: iterations, fields: shape.fields))
    }

    /// Creates several iterations in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ iterations: [Iteration.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
        try await create(iterations, FieldShape<Model, Iteration.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several iterations in one call and returns them as ``Iteration/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func update(_ updates: [Iteration.BulkUpdate]) async throws -> Page<Iteration.Full> {
        try await update(updates, .full)
    }

    /// Updates 1 to 100 iterations in one call and returns them as the API answers: a page of the updated iterations.
    ///
    /// Only the fields set in each update are sent. The page holds every iteration updated and ``Page/nextCursor`` is
    /// `nil`. A count outside 1 to 100, or an update with a value outside the limits a single update states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update is named by its place
    /// in `updates`, such as `iterations[2].name`. An id that is not an iteration is answered with the same error, and
    /// none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each iteration to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each iteration.
    public func update<Model>(
        _ updates: [Iteration.BulkUpdate],
        _ shape: Iteration.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Iteration.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(BulkUpdateIterationsRequest<Model>(updates: updates, fields: shape.fields))
    }

    /// Updates several iterations in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Iteration.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
        try await update(updates, FieldShape<Model, Iteration.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 iterations in one call.
    ///
    /// An id that is not an iteration throws ``ShortcutError/validation(fields:response:)``, and none of them is
    /// deleted. A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The iterations to delete, from 1 to 100.
    public func delete(_ ids: [Iteration.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "iteration_ids", reason: "must be 1 to 100 iterations")], response: nil)
        }

        try await client.perform(BulkDeleteIterationsRequest(ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `iterations`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "iterations", reason: "must be 1 to 100 iterations")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "iterations[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
