import Foundation

extension Collection {
    /// A list of collections, paged by cursor: all the workspace's collections, or those a doc belongs to.
    ///
    /// ```swift
    /// let collections = try await client.collections.list()                // the workspace's collections
    /// let mine = try await client.collections.list(filter: .favorited)     // the ones you favorited
    /// ```
    ///
    /// Every operation takes a ``Collection/Shape`` that says what comes back. With none, it is ``Collection/Slim``. Pass `.full`
    /// for ``Collection/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of collections, as ``Collection/Slim`` values. Options are as in ``list(_:limit:order:filter:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Collection.OrderField>? = nil,
            filter: Collection.Filter? = nil
        ) async throws -> Page<Collection.Slim> {
            try await list(.slim, limit: limit, order: order, filter: filter)
        }

        /// One page of collections, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each collection, such as `.full`.
        ///   - limit: How many collections a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the collections are ordered. The API's default applies when `nil`.
        ///   - filter: Which collections are included. The API leaves archived ones out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Collection.Shape<Model>,
            limit: Int? = nil,
            order: Order<Collection.OrderField>? = nil,
            filter: Collection.Filter? = nil
        ) async throws -> Page<Model> where Model.ID == Collection.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, filter: filter))
        }

        /// One page of collections, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Collection.OrderField>? = nil,
            filter: Collection.Filter? = nil
        ) async throws -> Page<Model> where Model.Field == Collection.Field, Model.ID == Collection.ID {
            try await list(FieldShape<Model, Collection.Field>(model), limit: limit, order: order, filter: filter)
        }

        /// The page of ``Collection/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Collection.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of collections that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each collection. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Collection.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Collection.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, filter: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of collections that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Collection.Field, Model.ID == Collection.ID {
            try await list(after: cursor, FieldShape<Model, Collection.Field>(model))
        }

        /// Every collection, as ``Collection/Slim`` values. Options are as in ``all(_:limit:order:filter:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Collection.OrderField>? = nil,
            filter: Collection.Filter? = nil
        ) -> PageSequence<Collection.Slim> {
            all(.slim, limit: limit, order: order, filter: filter)
        }

        /// Every collection, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Collection.Shape<Model>,
            limit: Int? = nil,
            order: Order<Collection.OrderField>? = nil,
            filter: Collection.Filter? = nil
        ) -> PageSequence<Model> where Model.ID == Collection.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, filter: filter)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every collection, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Collection.OrderField>? = nil,
            filter: Collection.Filter? = nil
        ) -> PageSequence<Model> where Model.Field == Collection.Field, Model.ID == Collection.ID {
            all(FieldShape<Model, Collection.Field>(model), limit: limit, order: order, filter: filter)
        }

        private func firstPage<Model>(
            _ shape: Collection.Shape<Model>,
            limit: Int?,
            order: Order<Collection.OrderField>?,
            filter: Collection.Filter?
        ) throws -> PageRequest<Model> where Model.ID == Collection.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let filter {
                parameters.append(filter.queryItem)
            }

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Docs.ByID {
    /// The collections the doc belongs to. See ``Collection/Listing``.
    public var collections: Collection.Listing {
        Collection.Listing(client: client, path: "/documents/\(self.id.rawValue.uuidString.lowercased())/collections")
    }
}
