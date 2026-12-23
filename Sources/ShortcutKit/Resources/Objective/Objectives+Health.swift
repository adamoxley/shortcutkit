import Foundation

extension Objectives.ByID {
    /// The operations on the objective's health updates.
    ///
    /// ```swift
    /// let update = try await client.objectives(id).health.create(.init(status: .onTrack, text: "Back on schedule."))
    /// ```
    ///
    /// A health update is the same ``Epic/Health`` an epic has, as the API shares the schema.
    public var health: Health {
        Health(client: client, objective: id)
    }

    /// The operations on one objective's health updates, from ``Objectives/ByID/health``.
    ///
    /// The collection operations (`list`, `all`, `create`) are called on `client.objectives(id).health`. An operation
    /// on one update is called on `client.objectives(id).health(healthID)`.
    ///
    /// Every operation returns an ``Epic/Health/Full``, as the API does. Pass the type of a model of your own to ask
    /// for fewer fields.
    public struct Health: Sendable {
        let client: ShortcutClient
        let objective: Objective.ID

        // MARK: - One update

        /// The operations on one health update.
        ///
        /// ```swift
        /// let update = try await client.objectives(id).health(healthID).get(.full)
        /// ```
        ///
        /// - Parameter id: The update. Take it from a list or from an objective's health updates.
        public func callAsFunction(_ id: Epic.Health.ID) -> ByID {
            ByID(client: client, objective: objective, id: id)
        }

        // MARK: - List

        /// One page of the objective's health updates, as ``Epic/Health/Full`` values. Options are as in
        /// ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) async throws -> Page<Epic.Health.Full> {
            try await list(.full, limit: limit, order: order)
        }

        /// One page of the objective's health updates, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its
        /// cursor already stands for the first page's limit and order.
        ///
        /// - Parameters:
        ///   - shape: What to return for each update.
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

        /// The page of ``Epic/Health/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Epic.Health.Full> {
            try await list(after: cursor, .full)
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

        /// Every health update of the objective, as ``Epic/Health/Full`` values. Options are as in
        /// ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Epic.Health.OrderField>? = nil
        ) -> PageSequence<Epic.Health.Full> {
            all(.full, limit: limit, order: order)
        }

        /// Every health update of the objective, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        ///
        /// - Parameters:
        ///   - shape: What to return for each update.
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

        /// Posts a health update to the objective and returns it as an ``Epic/Health/Full``. See ``create(_:_:)``.
        public func create(_ create: Epic.Health.Create) async throws -> Epic.Health.Full {
            try await self.create(create, .full)
        }

        /// Posts a health update to the objective.
        ///
        /// - Parameters:
        ///   - create: The status, and the text to go with it.
        ///   - shape: What to return.
        /// - Returns: The update that was made.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such objective.
        public func create<Model>(
            _ create: Epic.Health.Create,
            _ shape: Epic.Health.Shape<Model>
        ) async throws -> Model where Model.ID == Epic.Health.ID {
            let request = CreateObjectiveHealthRequest<Model>(objective: objective, body: create, fields: shape.fields)

            return try await client.perform(request).entity
        }

        /// Posts a health update to the objective and returns it as a model that declares its own fields.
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
                path: "/objectives/\(objective.rawValue)/objective-healths",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}

extension Objectives.ByID.Health {
    /// The operations on one health update, from ``Objectives/ByID/Health/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let objective: Objective.ID
        let id: Epic.Health.ID

        /// The health update, as an ``Epic/Health/Full``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such update.
        public func get() async throws -> Epic.Health.Full {
            try await get(.full)
        }

        /// The health update.
        ///
        /// - Parameter shape: What to return.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such update, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Epic.Health.Shape<Model>) async throws -> Model
        where Model.ID == Epic.Health.ID {
            try await client.perform(
                GetObjectiveHealthRequest<Model>(objective: objective, health: id, fields: shape.fields)
            ).entity
        }

        /// The health update, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Epic.Health.Field, Model.ID == Epic.Health.ID {
            try await get(FieldShape<Model, Epic.Health.Field>(model))
        }

        /// Changes the health update and returns it as an ``Epic/Health/Full`` afterwards. See ``update(with:_:)``.
        public func update(with update: Epic.Health.Update) async throws -> Epic.Health.Full {
            try await self.update(with: update, .full)
        }

        /// Changes the health update and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such update, and
        ///   ``ShortcutError/validation(fields:response:)``, with no fields, when it is not yours: only the author of
        ///   an update can change it, and the API answers 422 to anyone else.
        public func update<Model>(
            with update: Epic.Health.Update,
            _ shape: Epic.Health.Shape<Model>
        ) async throws -> Model where Model.ID == Epic.Health.ID {
            let request = UpdateObjectiveHealthRequest<Model>(
                objective: objective, health: id, update: update, fields: shape.fields)

            return try await client.perform(request).entity
        }

        /// Changes the health update and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Epic.Health.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Epic.Health.Field, Model.ID == Epic.Health.ID {
            try await self.update(with: update, FieldShape<Model, Epic.Health.Field>(model))
        }
    }
}
