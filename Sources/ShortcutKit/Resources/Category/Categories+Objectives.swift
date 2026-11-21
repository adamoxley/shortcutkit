import Foundation

extension Categories.ByID {
    /// The objectives in the category.
    ///
    /// ```swift
    /// for try await objective in client.categories(id).objectives.all() {
    ///     print(objective.name)
    /// }
    /// ```
    public var objectives: CategoryObjectives {
        CategoryObjectives(client: client, category: self.id)
    }

    /// The operations on the objectives in one category, from ``Categories/ByID/objectives``.
    ///
    /// Every operation takes a ``Objective/Shape`` that says what comes back. With none, it is ``Objective/Slim``. Pass `.full`
    /// for ``Objective/Full``, or the type of a model of your own.
    public struct CategoryObjectives: Sendable {
        let client: ShortcutClient
        let category: Category.ID

        // MARK: - List

        /// One page of the category's objectives, as ``Objective/Slim`` values. Options are as in
        /// ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Objective.OrderField>? = nil,
            archived: Objective.ArchivedFilter? = nil
        ) async throws -> Page<Objective.Slim> {
            try await list(.slim, limit: limit, order: order, archived: archived)
        }

        /// One page of the category's objectives, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each objective, such as `.full`.
        ///   - limit: How many objectives a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the objectives are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived objectives are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such category.
        public func list<Model>(
            _ shape: Objective.Shape<Model>,
            limit: Int? = nil,
            order: Order<Objective.OrderField>? = nil,
            archived: Objective.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Objective.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of the category's objectives, as a model that declares its own fields.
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
        public func list<Model>(
            after cursor: String,
            _ shape: Objective.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Objective.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of objectives that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Objective.Field, Model.ID == Objective.ID {
            try await list(after: cursor, FieldShape<Model, Objective.Field>(model))
        }

        // MARK: - All

        /// Every objective in the category, as ``Objective/Slim`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Objective.OrderField>? = nil,
            archived: Objective.ArchivedFilter? = nil
        ) -> PageSequence<Objective.Slim> {
            all(.slim, limit: limit, order: order, archived: archived)
        }

        /// Every objective in the category, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Objective.Shape<Model>,
            limit: Int? = nil,
            order: Order<Objective.OrderField>? = nil,
            archived: Objective.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Objective.ID {
            do {
                let request: PageRequest<Model> = try firstPage(
                    shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every objective in the category, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Objective.OrderField>? = nil,
            archived: Objective.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Objective.Field, Model.ID == Objective.ID {
            all(FieldShape<Model, Objective.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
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

            return PageRequest(
                path: "/categories/\(category.rawValue)/objectives",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
