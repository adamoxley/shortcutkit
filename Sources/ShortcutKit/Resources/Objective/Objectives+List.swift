import Foundation

extension Objectives {
    /// One page of objectives, as ``Objective/Slim`` values. Options are as in ``list(_:limit:order:archived:)``.
    public func list(
        limit: Int? = nil,
        order: Order<Objective.OrderField>? = nil,
        archived: Objective.ArchivedFilter? = nil
    ) async throws -> Page<Objective.Slim> {
        try await list(.slim, limit: limit, order: order, archived: archived)
    }

    /// One page of objectives, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its cursor already
    /// stands for the first page's limit, order and filter.
    ///
    /// - Parameters:
    ///   - shape: What to return for each objective, such as `.full`.
    ///   - limit: How many objectives a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the objectives are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived objectives are included. They are left out when `nil`.
    /// - Returns: The objectives on the page, and the cursor for the next page if there is one.
    public func list<Model>(
        _ shape: Objective.Shape<Model>,
        limit: Int? = nil,
        order: Order<Objective.OrderField>? = nil,
        archived: Objective.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Objective.ID {
        try await client.perform(Self.firstPage(shape, limit: limit, order: order, archived: archived))
    }

    /// One page of objectives, as a model that declares its own fields. Options are as in
    /// ``list(_:limit:order:archived:)``.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Objective.OrderField>? = nil,
        archived: Objective.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Objective.Field, Model.ID == Objective.ID {
        try await list(FieldShape<Model, Objective.Field>(model), limit: limit, order: order, archived: archived)
    }

    /// The page of ``Objective/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Objective.Slim> {
        try await list(after: cursor, .slim)
    }

    /// The page of objectives that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - shape: What to return for each objective. Use the shape the first page used.
    public func list<Model>(after cursor: String, _ shape: Objective.Shape<Model>) async throws -> Page<Model>
    where Model.ID == Objective.ID {
        let first: PageRequest<Model> = try Self.firstPage(shape, limit: nil, order: nil, archived: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// The page of objectives that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(after cursor: String, _ model: Model.Type) async throws -> Page<Model>
    where Model.Field == Objective.Field, Model.ID == Objective.ID {
        try await list(after: cursor, FieldShape<Model, Objective.Field>(model))
    }

    /// Every objective, as ``Objective/Slim`` values. Options are as in ``all(_:limit:order:archived:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Objective.OrderField>? = nil,
        archived: Objective.ArchivedFilter? = nil
    ) -> PageSequence<Objective.Slim> {
        all(.slim, limit: limit, order: order, archived: archived)
    }

    /// Every objective, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
    /// so they are never sent again, apart from `fields`. Stopping early fetches no more pages than were needed, an
    /// error on any page ends the sequence, and cancelling the task stops it fetching. It does not say whether what it
    /// produced is the complete list.
    ///
    /// - Parameters:
    ///   - shape: What to return for each objective, such as `.full`.
    ///   - limit: How many objectives each page holds, from 1 to 100. A value outside that range makes the sequence throw
    ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    ///   - order: How the objectives are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived objectives are included. They are left out when `nil`.
    public func all<Model>(
        _ shape: Objective.Shape<Model>,
        limit: Int? = nil,
        order: Order<Objective.OrderField>? = nil,
        archived: Objective.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Objective.ID {
        do {
            let request: PageRequest<Model> = try Self.firstPage(shape, limit: limit, order: order, archived: archived)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// Every objective, as a model that declares its own fields. Options are as in ``all(_:limit:order:archived:)``.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Objective.OrderField>? = nil,
        archived: Objective.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Objective.Field, Model.ID == Objective.ID {
        all(FieldShape<Model, Objective.Field>(model), limit: limit, order: order, archived: archived)
    }

    static func firstPage<Model>(
        _ shape: Objective.Shape<Model>,
        limit: Int?,
        order: Order<Objective.OrderField>?,
        archived: Objective.ArchivedFilter?
    ) throws -> PageRequest<Model> where Model.ID == Objective.ID {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        if let order {
            parameters += order.queryItems
        }

        if let archived {
            parameters.append(archived.queryItem)
        }

        return PageRequest(path: "/objectives", parameters: parameters, fields: shape.fields.queryItem)
    }
}
