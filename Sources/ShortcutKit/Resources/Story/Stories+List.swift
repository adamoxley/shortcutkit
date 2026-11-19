import Foundation

extension Stories {
    /// One page of stories, as ``Story/Slim`` values. Options are as in ``list(_:limit:order:archived:ids:)``.
    public func list(
        limit: Int? = nil,
        order: Order<Story.OrderField>? = nil,
        archived: Story.ArchivedFilter? = nil,
        ids: [Story.ID]? = nil
    ) async throws -> Page<Story.Slim> {
        try await list(.slim, limit: limit, order: order, archived: archived, ids: ids)
    }

    /// One page of stories, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its cursor already
    /// stands for the first page's limit, order, filter and ids.
    ///
    /// - Parameters:
    ///   - shape: What to return for each story, such as `.full`.
    ///   - limit: How many stories a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the stories are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived stories are included. They are left out when `nil`.
    ///   - ids: Only these stories are listed. An empty list throws ``ShortcutError/validation(fields:response:)``
    ///     before anything is sent.
    /// - Returns: The stories on the page, and the cursor for the next page if there is one.
    public func list<Model>(
        _ shape: Story.Shape<Model>,
        limit: Int? = nil,
        order: Order<Story.OrderField>? = nil,
        archived: Story.ArchivedFilter? = nil,
        ids: [Story.ID]? = nil
    ) async throws -> Page<Model> where Model.ID == Story.ID {
        try await client.perform(Self.firstPage(shape, limit: limit, order: order, archived: archived, ids: ids))
    }

    /// One page of stories, as a model that declares its own fields. Options are as in
    /// ``list(_:limit:order:archived:ids:)``.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Story.OrderField>? = nil,
        archived: Story.ArchivedFilter? = nil,
        ids: [Story.ID]? = nil
    ) async throws -> Page<Model> where Model.Field == Story.Field, Model.ID == Story.ID {
        try await list(
            FieldShape<Model, Story.Field>(model), limit: limit, order: order, archived: archived, ids: ids)
    }

    /// The page of ``Story/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Story.Slim> {
        try await list(after: cursor, .slim)
    }

    /// The page of stories that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - shape: What to return for each story. Use the shape the first page used.
    public func list<Model>(after cursor: String, _ shape: Story.Shape<Model>) async throws -> Page<Model>
    where Model.ID == Story.ID {
        let first: PageRequest<Model> = try Self.firstPage(shape, limit: nil, order: nil, archived: nil, ids: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// The page of stories that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(after cursor: String, _ model: Model.Type) async throws -> Page<Model>
    where Model.Field == Story.Field, Model.ID == Story.ID {
        try await list(after: cursor, FieldShape<Model, Story.Field>(model))
    }

    /// Every story, as ``Story/Slim`` values. Options are as in ``all(_:limit:order:archived:ids:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Story.OrderField>? = nil,
        archived: Story.ArchivedFilter? = nil,
        ids: [Story.ID]? = nil
    ) -> PageSequence<Story.Slim> {
        all(.slim, limit: limit, order: order, archived: archived, ids: ids)
    }

    /// Every story, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
    /// so they are never sent again, apart from `fields`. Stopping early fetches no more pages than were needed, an
    /// error on any page ends the sequence, and cancelling the task stops it fetching. It does not say whether what it
    /// produced is the complete list.
    ///
    /// - Parameters:
    ///   - shape: What to return for each story, such as `.full`.
    ///   - limit: How many stories each page holds, from 1 to 100. A value outside that range makes the sequence throw
    ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    ///   - order: How the stories are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived stories are included. They are left out when `nil`.
    ///   - ids: Only these stories are listed.
    public func all<Model>(
        _ shape: Story.Shape<Model>,
        limit: Int? = nil,
        order: Order<Story.OrderField>? = nil,
        archived: Story.ArchivedFilter? = nil,
        ids: [Story.ID]? = nil
    ) -> PageSequence<Model> where Model.ID == Story.ID {
        do {
            let request: PageRequest<Model> = try Self.firstPage(
                shape, limit: limit, order: order, archived: archived, ids: ids)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// Every story, as a model that declares its own fields. Options are as in ``all(_:limit:order:archived:ids:)``.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Story.OrderField>? = nil,
        archived: Story.ArchivedFilter? = nil,
        ids: [Story.ID]? = nil
    ) -> PageSequence<Model> where Model.Field == Story.Field, Model.ID == Story.ID {
        all(FieldShape<Model, Story.Field>(model), limit: limit, order: order, archived: archived, ids: ids)
    }

    static func firstPage<Model>(
        _ shape: Story.Shape<Model>,
        limit: Int?,
        order: Order<Story.OrderField>?,
        archived: Story.ArchivedFilter?,
        ids: [Story.ID]?
    ) throws -> PageRequest<Model> where Model.ID == Story.ID {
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

        if let ids {
            guard !ids.isEmpty else {
                throw ShortcutError.validation(fields: [.init(name: "ids", reason: "must not be empty")], response: nil)
            }

            parameters.append(URLQueryItem(name: "ids", value: ids.map { String($0.rawValue) }.joined(separator: ",")))
        }

        return PageRequest(path: "/stories", parameters: parameters, fields: shape.fields.queryItem)
    }
}
