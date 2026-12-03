import Foundation

extension Teams {
    // MARK: - Bulk create

    /// Creates several teams in one call and returns them as ``Team/Full`` values. Options are as in the overload that
    /// takes a shape.
    public func create(_ teams: [Team.Create]) async throws -> Page<Team.Full> {
        try await create(teams, .full)
    }

    /// Creates 1 to 100 teams in one call and returns them as the API answers: a page of the new teams.
    ///
    /// The request asks for a page as large as the number of teams, so every new team is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a team with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected team
    /// is named by its place in `teams`, such as `teams[2].name`. When the API rejects one, it creates none.
    ///
    /// - Parameters:
    ///   - teams: The teams to create, from 1 to 100.
    ///   - shape: What to return for each team.
    public func create<Model>(
        _ teams: [Team.Create],
        _ shape: Team.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Team.ID {
        let violations = Self.violations(of: teams.map { $0.violations() }, count: teams.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateTeamsRequest<Model>(teams: teams, fields: shape.fields))
    }

    /// Creates several teams in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ teams: [Team.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
        try await create(teams, FieldShape<Model, Team.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several teams in one call and returns them as ``Team/Full`` values. Options are as in the overload that
    /// takes a shape.
    public func update(
        _ updates: [Team.BulkUpdate],
        archived: Team.ArchivedFilter? = nil
    ) async throws -> Page<Team.Full> {
        try await update(updates, .full, archived: archived)
    }

    /// Updates 1 to 100 teams in one call and returns them as the API answers: a page of the updated teams.
    ///
    /// Only the fields set in each update are sent. The page holds the teams updated that are not archived, as the
    /// API answers, so one this update archives is not on it. Pass `archived: .include` to have archived ones on
    /// the page too. ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside the
    /// limits a single update states, throws ``ShortcutError/validation(fields:response:)`` before anything is
    /// sent. A rejected update is named by its place in `updates`, such as `teams[2].name`. An id that is not a
    /// team is answered with the same error, and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each team to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each team.
    ///   - archived: Whether the page includes archived teams. They are left off when `nil`.
    public func update<Model>(
        _ updates: [Team.BulkUpdate],
        _ shape: Team.Shape<Model>,
        archived: Team.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Team.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateTeamsRequest<Model>(updates: updates, archived: archived, fields: shape.fields))
    }

    /// Updates several teams in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Team.BulkUpdate],
        _ model: Model.Type,
        archived: Team.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
        try await update(updates, FieldShape<Model, Team.Field>(model), archived: archived)
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `teams`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "teams", reason: "must be 1 to 100 teams")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "teams[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
