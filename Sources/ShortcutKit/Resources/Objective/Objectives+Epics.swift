import Foundation

extension Objectives.ByID {
    /// The epics in the objective.
    ///
    /// ```swift
    /// for try await epic in client.objectives(id).epics.all() {
    ///     print(epic.name)
    /// }
    /// ```
    public var epics: ObjectiveEpics {
        ObjectiveEpics(client: client, objective: self.id)
    }

    /// The operations on the epics in one objective, from ``Objectives/ByID/epics``.
    ///
    /// Every operation returns an ``Epic/Slim``, as the API does for an objective's epics. Pass the type of a
    /// model of your own to ask for other fields.
    public struct ObjectiveEpics: Sendable {
        let client: ShortcutClient
        let objective: Objective.ID

        // MARK: - List

        /// One page of the objective's epics, as ``Epic/Slim`` values. Options are as in
        /// ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Epic.OrderField>? = nil,
            archived: Epic.ArchivedFilter? = nil
        ) async throws -> Page<Epic.Slim> {
            try await list(.slim, limit: limit, order: order, archived: archived)
        }

        /// One page of the objective's epics, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each epic, such as `.full`.
        ///   - limit: How many epics a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the epics are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived epics are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such objective.
        func list<Model>(
            _ shape: Epic.Shape<Model>,
            limit: Int? = nil,
            order: Order<Epic.OrderField>? = nil,
            archived: Epic.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Epic.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of the objective's epics, as a model that declares its own fields.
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
        func list<Model>(
            after cursor: String,
            _ shape: Epic.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Epic.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of epics that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
            try await list(after: cursor, FieldShape<Model, Epic.Field>(model))
        }

        // MARK: - All

        /// Every epic in the objective, as ``Epic/Slim`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Epic.OrderField>? = nil,
            archived: Epic.ArchivedFilter? = nil
        ) -> PageSequence<Epic.Slim> {
            all(.slim, limit: limit, order: order, archived: archived)
        }

        /// Every epic in the objective, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        func all<Model>(
            _ shape: Epic.Shape<Model>,
            limit: Int? = nil,
            order: Order<Epic.OrderField>? = nil,
            archived: Epic.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Epic.ID {
            do {
                let request: PageRequest<Model> = try firstPage(
                    shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every epic in the objective, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Epic.OrderField>? = nil,
            archived: Epic.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
            all(FieldShape<Model, Epic.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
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
                path: "/objectives/\(objective.rawValue)/epics",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
