import Foundation

extension Epics {
    // MARK: - Bulk update

    /// Updates several epics in one call and returns them as ``Epic/Full`` values. Options are as in the overload that
    /// takes a shape.
    public func update(
        _ updates: [Epic.BulkUpdate],
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Epic.Full> {
        try await update(updates, .full, archived: archived)
    }

    /// Updates 1 to 100 epics in one call and returns them as the API answers: a page of the updated epics.
    ///
    /// Only the fields set in each update are sent. The page holds the epics updated that are not archived, as the
    /// API answers, so one this update archives is not on it. Pass `archived: .include` to have archived ones on
    /// the page too. ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside the
    /// limits a single update states, throws ``ShortcutError/validation(fields:response:)`` before anything is
    /// sent. A rejected update is named by its place in `updates`, such as `epics[2].name`. An id that is not a
    /// epic is answered with the same error, and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each epic to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each epic.
    ///   - archived: Whether the page includes archived epics. They are left off when `nil`.
    public func update<Model>(
        _ updates: [Epic.BulkUpdate],
        _ shape: Epic.Shape<Model>,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Epic.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateEpicsRequest<Model>(updates: updates, archived: archived, fields: shape.fields))
    }

    /// Updates several epics in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Epic.BulkUpdate],
        _ model: Model.Type,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
        try await update(updates, FieldShape<Model, Epic.Field>(model), archived: archived)
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 epics in one call.
    ///
    /// An id that is not a epic throws ``ShortcutError/validation(fields:response:)``, and none of them is deleted. A
    /// count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The epics to delete, from 1 to 100.
    ///   - force: Whether to delete epics that are not archived. The API deletes only archived ones otherwise.
    public func delete(_ ids: [Epic.ID], force: Bool = false) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "epic_ids", reason: "must be 1 to 100 epics")], response: nil)
        }

        try await client.perform(BulkDeleteEpicsRequest(ids: ids, force: force))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `epics`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "epics", reason: "must be 1 to 100 epics")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "epics[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
