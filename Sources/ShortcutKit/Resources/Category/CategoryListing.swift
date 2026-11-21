import Foundation

extension Category {
    /// A list of categories, paged by cursor: all the workspace's categories, or those of one objective.
    ///
    /// ```swift
    /// let categories = try await client.categories.list()                // the workspace's categories
    /// let ofObjective = try await client.objectives(id).categories.all()  // an objective's categories
    /// ```
    ///
    /// Every operation takes a ``Category/Shape`` that says what comes back. With none, it is ``Category/Slim``. Pass `.full`
    /// for ``Category/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of categories, as ``Category/Slim`` values. Options are as in ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Category.OrderField>? = nil,
            archived: Category.ArchivedFilter? = nil
        ) async throws -> Page<Category.Slim> {
            try await list(.slim, limit: limit, order: order, archived: archived)
        }

        /// One page of categories, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each category, such as `.full`.
        ///   - limit: How many categories a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the categories are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived categories are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Category.Shape<Model>,
            limit: Int? = nil,
            order: Order<Category.OrderField>? = nil,
            archived: Category.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Category.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of categories, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Category.OrderField>? = nil,
            archived: Category.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
            try await list(FieldShape<Model, Category.Field>(model), limit: limit, order: order, archived: archived)
        }

        /// The page of ``Category/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Category.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of categories that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each category. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Category.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Category.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of categories that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
            try await list(after: cursor, FieldShape<Model, Category.Field>(model))
        }

        /// Every category, as ``Category/Slim`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Category.OrderField>? = nil,
            archived: Category.ArchivedFilter? = nil
        ) -> PageSequence<Category.Slim> {
            all(.slim, limit: limit, order: order, archived: archived)
        }

        /// Every category, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Category.Shape<Model>,
            limit: Int? = nil,
            order: Order<Category.OrderField>? = nil,
            archived: Category.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Category.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every category, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Category.OrderField>? = nil,
            archived: Category.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
            all(FieldShape<Model, Category.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
            _ shape: Category.Shape<Model>,
            limit: Int?,
            order: Order<Category.OrderField>?,
            archived: Category.ArchivedFilter?
        ) throws -> PageRequest<Model> where Model.ID == Category.ID {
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

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Objectives.ByID {
    /// The objective's categories. See ``Category/Listing``.
    public var categories: Category.Listing {
        Category.Listing(client: client, path: "/objectives/\(self.id.rawValue)/categories")
    }
}
