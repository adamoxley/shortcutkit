import Foundation

extension Doc {
    /// A list of docs, paged by cursor: all the workspace's docs.
    ///
    /// ```swift
    /// let docs = try await client.docs.list()
    /// ```
    ///
    /// Every operation takes a ``Doc/Shape`` that says what comes back. With none, it is ``Doc/Summary``. Pass `.full`
    /// for ``Doc/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of docs, as ``Doc/Summary`` values. Options are as in ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Doc.OrderField>? = nil,
            archived: Doc.ArchivedFilter? = nil
        ) async throws -> Page<Doc.Summary> {
            try await list(.summary, limit: limit, order: order, archived: archived)
        }

        /// One page of docs, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each doc, such as `.full`.
        ///   - limit: How many docs a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the docs are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived docs are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Doc.Shape<Model>,
            limit: Int? = nil,
            order: Order<Doc.OrderField>? = nil,
            archived: Doc.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Doc.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of docs, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Doc.OrderField>? = nil,
            archived: Doc.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Doc.Field, Model.ID == Doc.ID {
            try await list(FieldShape<Model, Doc.Field>(model), limit: limit, order: order, archived: archived)
        }

        /// The page of ``Doc/Summary`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Doc.Summary> {
            try await list(after: cursor, .summary)
        }

        /// The page of docs that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each doc. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Doc.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Doc.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of docs that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Doc.Field, Model.ID == Doc.ID {
            try await list(after: cursor, FieldShape<Model, Doc.Field>(model))
        }

        /// Every doc, as ``Doc/Summary`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Doc.OrderField>? = nil,
            archived: Doc.ArchivedFilter? = nil
        ) -> PageSequence<Doc.Summary> {
            all(.summary, limit: limit, order: order, archived: archived)
        }

        /// Every doc, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Doc.Shape<Model>,
            limit: Int? = nil,
            order: Order<Doc.OrderField>? = nil,
            archived: Doc.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Doc.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every doc, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Doc.OrderField>? = nil,
            archived: Doc.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Doc.Field, Model.ID == Doc.ID {
            all(FieldShape<Model, Doc.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
            _ shape: Doc.Shape<Model>,
            limit: Int?,
            order: Order<Doc.OrderField>?,
            archived: Doc.ArchivedFilter?
        ) throws -> PageRequest<Model> where Model.ID == Doc.ID {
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
