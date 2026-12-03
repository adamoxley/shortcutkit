import Foundation

extension Members {
    /// Updates several members in one call and returns them as ``Member/Full`` values. Options are as in the overload that
    /// takes a shape.
    public func update(
        _ updates: [Member.BulkUpdate],
        disabled: Member.DisabledFilter? = nil
    ) async throws -> Page<Member.Full> {
        try await update(updates, .full, disabled: disabled)
    }

    /// Updates 1 to 100 members in one call and returns them as the API answers: a page of the updated members.
    ///
    /// Only the fields set in each update are sent. The page holds every member updated that is not disabled, as the API
    /// answers, so a member this update disables is not on it. Pass `disabled: .include` to have disabled members on the
    /// page too. ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside what a single update
    /// accepts, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update is named
    /// by its place in `updates`, such as `members[2].role`. An id that is not a member is answered with the same error,
    /// and none of the updates is applied.
    ///
    /// Disabling a member removes them from their teams, and enabling them again does not put them back.
    ///
    /// - Parameters:
    ///   - updates: Each member to update and the fields to change on them, from 1 to 100.
    ///   - shape: What to return for each member.
    ///   - disabled: Whether the page includes disabled members. They are left off when `nil`.
    public func update<Model>(
        _ updates: [Member.BulkUpdate],
        _ shape: Member.Shape<Model>,
        disabled: Member.DisabledFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Member.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateMembersRequest<Model>(updates: updates, disabled: disabled, fields: shape.fields))
    }

    /// Updates several members in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Member.BulkUpdate],
        _ model: Model.Type,
        disabled: Member.DisabledFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Member.Field, Model.ID == Member.ID {
        try await update(updates, FieldShape<Model, Member.Field>(model), disabled: disabled)
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `members`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "members", reason: "must be 1 to 100 members")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "members[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
