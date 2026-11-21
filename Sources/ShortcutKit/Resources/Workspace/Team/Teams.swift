import Foundation

extension ShortcutClient {
    /// Operations on teams.
    public var teams: Teams {
        Teams(client: self)
    }
}

/// Operations on teams, reached through ``ShortcutClient/teams``.
///
/// `create` and the lists are called on `client.teams`. An operation on one team is called on
/// `client.teams(id)`, which names the team once, as the path does. The members and stories of a team are listed on
/// `client.teams(id).members` and `client.teams(id).stories`. The teams of an epic, an iteration, an objective or a
/// member are listed on `teams` of that resource.
///
/// Every operation that returns a team takes a ``Team/Shape`` that says what comes back. With none, it is
/// ``Team/Slim``. Pass `.full` for ``Team/Full``, or the type of a model of your own.
public struct Teams: Sendable {
    let client: ShortcutClient

    /// The operations on one team.
    ///
    /// ```swift
    /// let team = try await client.teams(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The team. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Team.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Team.Listing {
        Team.Listing(client: client, path: "/teams")
    }

    // MARK: - List

    /// One page of the workspace's teams, as ``Team/Slim`` values. See ``Team/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Team.OrderField>? = nil,
        archived: Team.ArchivedFilter? = nil
    ) async throws -> Page<Team.Slim> {
        try await listing.list(limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's teams. See ``Team/Listing/list(_:limit:order:archived:)``.
    public func list<Model>(
        _ shape: Team.Shape<Model>,
        limit: Int? = nil,
        order: Order<Team.OrderField>? = nil,
        archived: Team.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Team.ID {
        try await listing.list(shape, limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's teams, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Team.OrderField>? = nil,
        archived: Team.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
        try await listing.list(model, limit: limit, order: order, archived: archived)
    }

    /// The page of ``Team/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Team.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of teams that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Team.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Team.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of teams that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every team in the workspace, as ``Team/Slim`` values. See ``Team/Listing/all(_:limit:order:archived:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Team.OrderField>? = nil,
        archived: Team.ArchivedFilter? = nil
    ) -> PageSequence<Team.Slim> {
        listing.all(limit: limit, order: order, archived: archived)
    }

    /// Every team in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Team.Shape<Model>,
        limit: Int? = nil,
        order: Order<Team.OrderField>? = nil,
        archived: Team.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Team.ID {
        listing.all(shape, limit: limit, order: order, archived: archived)
    }

    /// Every team in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Team.OrderField>? = nil,
        archived: Team.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Team.Field, Model.ID == Team.ID {
        listing.all(model, limit: limit, order: order, archived: archived)
    }

    // MARK: - Create

    /// Creates a team and returns it as a ``Team/Slim``. See ``create(_:_:)``.
    public func create(_ team: Team.Create) async throws -> Team.Slim {
        try await create(team, .slim)
    }

    /// Creates a team and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - team: The team to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ team: Team.Create,
        _ shape: Team.Shape<Model>
    ) async throws -> Model where Model.ID == Team.ID {
        let violations = team.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateTeamRequest<Model>(team: team, fields: shape.fields)).entity
    }

    /// Creates a team and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ team: Team.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Team.Field, Model.ID == Team.ID {
        try await create(team, FieldShape<Model, Team.Field>(model))
    }
}

extension Teams {
    /// The operations on one team, from ``Teams/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Team.ID

        /// The team, as a ``Team/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such team.
        public func get() async throws -> Team.Slim {
            try await get(.slim)
        }

        /// The team.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such team, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Team.Shape<Model>) async throws -> Model where Model.ID == Team.ID {
            try await client.perform(GetTeamRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The team, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Team.Field, Model.ID == Team.ID {
            try await get(FieldShape<Model, Team.Field>(model))
        }

        /// Updates the team and returns it as a ``Team/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Team.Update) async throws -> Team.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the team and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such team.
        public func update<Model>(
            with update: Team.Update,
            _ shape: Team.Shape<Model>
        ) async throws -> Model where Model.ID == Team.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateTeamRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the team and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Team.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Team.Field, Model.ID == Team.ID {
            try await self.update(with: update, FieldShape<Model, Team.Field>(model))
        }
    }
}
