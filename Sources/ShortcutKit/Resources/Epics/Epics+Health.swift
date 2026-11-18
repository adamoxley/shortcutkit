import Foundation

extension Epics.ByID {
    /// The operations on one epic's health updates, from ``Epics/ByID/health``.
    ///
    /// The collection operations (`list`, `all`, `create`) are called on `client.epics(id).health`. An operation on one update is
    /// called on `client.epics(id).health(healthID)`, which names the update once, as the path does.
    ///
    /// Every operation takes an ``Epic/Health/Shape`` that says what comes back. With none, it is ``Epic/Health/Slim``.
    /// Pass `.full` for ``Epic/Health/Full``, or `.fields([...])` for ``Epic/Health/Selection`` with only the fields
    /// you name. The shape also decides which `fields` the request sends.
    public struct Health: Sendable {
        let client: ShortcutClient
        let epic: Epic.ID

        // MARK: - One update

        /// The operations on one health update.
        ///
        /// ```swift
        /// let update = try await client.epics(id).health(healthID).get(.full)
        /// ```
        ///
        /// - Parameter id: The update. Take it from a list or from an epic's health updates.
        public func callAsFunction(_ id: Epic.Health.ID) -> ByID {
            ByID(client: client, epic: epic, id: id)
        }

        // MARK: - List

        /// One page of the epic's health updates, as ``Epic/Health/Slim`` values. Options are as in
        /// ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) async throws -> Page<Epic.Health.Slim> {
            try await list(.slim, limit: limit, order: order)
        }

        /// One page of the epic's health updates, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
        /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its cursor
        /// already stands for the first page's limit and order.
        ///
        /// - Parameters:
        ///   - shape: What to return for each update, such as `.full` or `.fields([.text])`.
        ///   - limit: How many updates a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default applies when
        ///     `nil`.
        ///   - order: How the updates are ordered. The API's default applies when `nil`.
        /// - Returns: The updates on the page, and the cursor for the next page if there is one.
        public func list<Model>(
            _ shape: Epic.Health.Shape<Model>,
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == Epic.Health.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of health updates, as a model that declares its own fields. Options are as in
        /// ``list(_:limit:order:)``.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == Epic.Health.Field, Model.ID == Epic.Health.ID {
            try await list(FieldShape<Model, Epic.Health.Field>(model), limit: limit, order: order)
        }

        /// The page of ``Epic/Health/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Epic.Health.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of health updates that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each update. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Epic.Health.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Epic.Health.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of health updates that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Epic.Health.Field, Model.ID == Epic.Health.ID {
            try await list(after: cursor, FieldShape<Model, Epic.Health.Field>(model))
        }

        // MARK: - All

        /// Every health update of the epic, as ``Epic/Health/Slim`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) -> PageSequence<Epic.Health.Slim> {
            all(.slim, limit: limit, order: order)
        }

        /// Every health update of the epic, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        ///
        /// - Parameters:
        ///   - shape: What to return for each update, such as `.full` or `.fields([.text])`.
        ///   - limit: How many updates each page holds, from 1 to 100. A value outside that range makes the sequence
        ///     throw ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
        ///   - order: How the updates are ordered. The API's default applies when `nil`.
        public func all<Model>(
            _ shape: Epic.Health.Shape<Model>,
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == Epic.Health.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every health update, as a model that declares its own fields. Options are as in ``all(_:limit:order:)``.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == Epic.Health.Field, Model.ID == Epic.Health.ID {
            all(FieldShape<Model, Epic.Health.Field>(model), limit: limit, order: order)
        }

        // MARK: - Create

        /// Posts a health update to the epic and returns it as a ``Epic/Health/Slim``. See ``create(_:_:)``.
        public func create(_ create: Epic.Health.Create) async throws -> Epic.Health.Slim {
            try await self.create(create, .slim)
        }

        /// Posts a health update to the epic.
        ///
        /// - Parameters:
        ///   - create: The status, and the text to go with it.
        ///   - shape: What to return, such as `.full` or `.fields([.createdAt])`.
        /// - Returns: The update that was made.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
        public func create<Model>(
            _ create: Epic.Health.Create,
            _ shape: Epic.Health.Shape<Model>
        ) async throws -> Model where Model.ID == Epic.Health.ID {
            let request = CreateEpicHealthRequest<Model>(epic: epic, body: create, fields: shape.fields)

            return try await client.perform(request).entity
        }

        /// Posts a health update to the epic and returns it as a model that declares its own fields.
        public func create<Model: FieldsModel>(
            _ create: Epic.Health.Create,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Epic.Health.Field, Model.ID == Epic.Health.ID {
            try await self.create(create, FieldShape<Model, Epic.Health.Field>(model))
        }

        private func firstPage<Model>(
            _ shape: Epic.Health.Shape<Model>,
            limit: Int?,
            order: Order<Epic.Health.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == Epic.Health.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(
                path: "/epics/\(epic.rawValue)/epic-healths",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}

extension Epics.ByID.Health {
    /// The operations on one health update, from ``Epics/ByID/Health/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let epic: Epic.ID
        let id: Epic.Health.ID

        /// The health update, as a ``Epic/Health/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such update.
        public func get() async throws -> Epic.Health.Slim {
            try await get(.slim)
        }

        /// The health update.
        ///
        /// - Parameter shape: What to return, such as `.full` or `.fields([.text])`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such update, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Epic.Health.Shape<Model>) async throws -> Model
        where Model.ID == Epic.Health.ID {
            try await client.perform(GetEpicHealthRequest<Model>(epic: epic, health: id, fields: shape.fields)).entity
        }

        /// The health update, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Epic.Health.Field, Model.ID == Epic.Health.ID {
            try await get(FieldShape<Model, Epic.Health.Field>(model))
        }
    }
}
