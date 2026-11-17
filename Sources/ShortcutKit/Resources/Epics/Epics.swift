import Foundation

extension ShortcutClient {
    /// Operations on epics.
    public var epics: Epics {
        Epics(client: self)
    }
}

/// Operations on epics, reached through ``ShortcutClient/epics``.
///
/// The collection operations (`list`, `all`) are called on `client.epics`. An operation on one epic is called on
/// `client.epics(id)`, which names the epic once, as the path does.
///
/// Every operation that returns an epic takes an ``Epic/Shape`` that says what comes back. With none, it is
/// ``Epic/Slim``. Pass `.full` for ``Epic/Full``, or `.fields([...])` for ``Epic/Selection`` with only the fields you
/// name. The shape also decides which `fields` the request sends.
public struct Epics: Sendable {
    let client: ShortcutClient

    // MARK: - One epic

    /// The operations on one epic.
    ///
    /// ```swift
    /// let epic = try await client.epics(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The epic. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Epic.ID) -> ByID {
        ByID(client: client, id: id)
    }

    // MARK: - List

    /// One page of epics, as ``Epic/Slim`` values. Options are as in ``list(_:limit:order:archived:)``.
    public func list(
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Epic.Slim> {
        try await list(.slim, limit: limit, order: order, archived: archived)
    }

    /// One page of epics, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its cursor already
    /// stands for the first page's limit, order and filter.
    ///
    /// - Parameters:
    ///   - shape: What to return for each epic, such as `.full` or `.fields([.deadline])`.
    ///   - limit: How many epics a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the epics are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived epics are included. They are left out when `nil`.
    /// - Returns: The epics on the page, and the cursor for the next page if there is one.
    public func list<Model>(
        _ shape: Epic.Shape<Model>,
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Epic.ID {
        try await client.perform(Self.firstPage(shape, limit: limit, order: order, archived: archived))
    }

    /// One page of epics, as a model that declares its own fields. Options are as in
    /// ``list(_:limit:order:archived:)``.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
        try await list(FieldShape<Model, Epic.Field>(model), limit: limit, order: order, archived: archived)
    }

    /// The page of ``Epic/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Epic.Slim> {
        try await list(after: cursor, .slim)
    }

    /// The page of epics that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - shape: What to return for each epic. Use the shape the first page used.
    public func list<Model>(after cursor: String, _ shape: Epic.Shape<Model>) async throws -> Page<Model>
    where Model.ID == Epic.ID {
        let first: PageRequest<Model> = try Self.firstPage(shape, limit: nil, order: nil, archived: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// The page of epics that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(after cursor: String, _ model: Model.Type) async throws -> Page<Model>
    where Model.Field == Epic.Field, Model.ID == Epic.ID {
        try await list(after: cursor, FieldShape<Model, Epic.Field>(model))
    }

    /// Every epic, as ``Epic/Slim`` values. Options are as in ``all(_:limit:order:archived:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) -> PageSequence<Epic.Slim> {
        all(.slim, limit: limit, order: order, archived: archived)
    }

    /// Every epic, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
    /// so they are never sent again, apart from `fields`. Stopping early fetches no more pages than were needed, an
    /// error on any page ends the sequence, and cancelling the task stops it fetching. It does not say whether what it
    /// produced is the complete list.
    ///
    /// - Parameters:
    ///   - shape: What to return for each epic, such as `.full` or `.fields([.deadline])`.
    ///   - limit: How many epics each page holds, from 1 to 100. A value outside that range makes the sequence throw
    ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    ///   - order: How the epics are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived epics are included. They are left out when `nil`.
    public func all<Model>(
        _ shape: Epic.Shape<Model>,
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Epic.ID {
        do {
            let request: PageRequest<Model> = try Self.firstPage(
                shape, limit: limit, order: order, archived: archived)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// Every epic, as a model that declares its own fields. Options are as in ``all(_:limit:order:archived:)``.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
        all(FieldShape<Model, Epic.Field>(model), limit: limit, order: order, archived: archived)
    }

    /// One page of an epic's health updates, the first or a later one.
    ///
    /// - Parameters:
    ///   - epic: The epic whose updates to list.
    ///   - fields: Which fields of each update to return.
    ///   - limit: How many updates a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default applies when `nil`.
    ///   - order: How the updates are ordered. The API's default applies when `nil`.
    /// - Returns: The updates on the page, and the cursor for the next page if there is one.
    public func healthUpdates(
        of epic: Epic.ID,
        fields: Fields<Epic.Health.Field> = .basic,
        limit: Int? = nil,
        order: Order<Epic.Health.OrderField>? = nil
    ) async throws -> Page<Epic.Health.Update> {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        if let order {
            parameters += order.queryItems
        }

        let request = PageRequest<Epic.Health.Update>(
            path: Self.healthPath(of: epic),
            parameters: parameters,
            fields: fields.queryItem
        )

        return try await client.perform(request)
    }

    /// The page of an epic's health updates that follows one. The cursor already stands for the first page's limit
    /// and order, so a later page takes no options.
    ///
    /// - Parameters:
    ///   - epic: The epic whose updates to list.
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - fields: Which fields of each update to return. Use the selection the first page used.
    public func healthUpdates(
        of epic: Epic.ID,
        after cursor: String,
        fields: Fields<Epic.Health.Field> = .basic
    ) async throws -> Page<Epic.Health.Update> {
        let first = PageRequest<Epic.Health.Update>(path: Self.healthPath(of: epic), fields: fields.queryItem)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Adds a health update to an epic.
    ///
    /// - Parameters:
    ///   - epic: The epic to add it to.
    ///   - status: How the epic is doing.
    ///   - text: Text to go with the update, or `nil` for none.
    ///   - fields: Which fields of the new update to return.
    /// - Returns: The update that was made.
    public func addHealthUpdate(
        to epic: Epic.ID,
        status: Epic.Health.Status,
        text: String? = nil,
        fields: Fields<Epic.Health.Field> = .basic
    ) async throws -> Epic.Health.Update {
        let request = CreateEpicHealthRequest(
            epic: epic,
            body: .init(status: status, text: text),
            fields: fields
        )

        return try await client.perform(request).entity
    }

    private static func healthPath(of epic: Epic.ID) -> String {
        "/epics/\(epic.rawValue)/epic-healths"
    }

    /// The workspace's epic workflow, with its default state and its states.
    ///
    /// The workflow belongs to the workspace and not to any one epic.
    ///
    /// - Parameter fields: Which fields of the workflow to return.
    public func workflow(fields: Fields<Epic.Workflow.Field> = .basic) async throws -> Epic.Workflow.Entity {
        try await client.perform(GetEpicWorkflowRequest(fields: fields)).entity
    }

    /// One page of the epic workflow's states, the first or a later one.
    ///
    /// - Parameters:
    ///   - fields: Which fields of each state to return.
    ///   - limit: How many states a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default applies when `nil`.
    ///   - order: How the states are ordered. The API's default applies when `nil`.
    /// - Returns: The states on the page, and the cursor for the next page if there is one.
    public func states(
        fields: Fields<Epic.State.Field> = .basic,
        limit: Int? = nil,
        order: Order<Epic.State.OrderField>? = nil
    ) async throws -> Page<Epic.State.Entity> {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        if let order {
            parameters += order.queryItems
        }

        let request = PageRequest<Epic.State.Entity>(
            path: "/epic-workflow/states",
            parameters: parameters,
            fields: fields.queryItem
        )

        return try await client.perform(request)
    }

    /// The page of the epic workflow's states that follows one. The cursor already stands for the first page's limit
    /// and order, so a later page takes no options.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - fields: Which fields of each state to return. Use the selection the first page used.
    public func states(
        after cursor: String,
        fields: Fields<Epic.State.Field> = .basic
    ) async throws -> Page<Epic.State.Entity> {
        let first = PageRequest<Epic.State.Entity>(path: "/epic-workflow/states", fields: fields.queryItem)

        return try await client.perform(first.next(cursor: cursor))
    }

    static func firstPage<Model>(
        _ shape: Epic.Shape<Model>,
        limit: Int?,
        order: Order<Epic.OrderField>?,
        archived: Epic.ArchivedFilter?
    ) throws -> PageRequest<Model> where Model.ID == Epic.ID {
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

        return PageRequest(
            path: "/epics", parameters: parameters, fields: shape.fields.queryItem, reportsRequestedFields: true)
    }
}

extension Epics {
    /// The operations on one epic, from ``Epics/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Epic.ID

        /// The epic, as a ``Epic/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
        public func get() async throws -> Epic.Slim {
            try await get(.slim)
        }

        /// The epic.
        ///
        /// - Parameter shape: What to return, such as `.full` or `.fields([.deadline])`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Epic.Shape<Model>) async throws -> Model where Model.ID == Epic.ID {
            try await client.perform(GetEpicRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The epic, as a model that declares its own fields.
        ///
        /// ```swift
        /// let epic = try await client.epics(id).get(MyEpic.self)
        /// ```
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Epic.Field, Model.ID == Epic.ID {
            try await get(FieldShape<Model, Epic.Field>(model))
        }

        /// Updates the epic and returns it as a ``Epic/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Epic.Update) async throws -> Epic.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the epic and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, description or external id outside the limits the API
        /// states throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - update: What to change. Every field you leave alone stays as it is.
        ///   - shape: What to return, such as `.full` or `.fields([.deadline])`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
        public func update<Model>(
            with update: Epic.Update,
            _ shape: Epic.Shape<Model>
        ) async throws -> Model where Model.ID == Epic.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateEpicRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the epic and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Epic.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Epic.Field, Model.ID == Epic.ID {
            try await self.update(with: update, FieldShape<Model, Epic.Field>(model))
        }
    }
}
