import Foundation

extension LinkedFile {
    /// A list of linked files, paged by cursor: all the workspace's linked files, or those of one story.
    ///
    /// ```swift
    /// let files = try await client.linkedFiles.list()                 // the workspace's linked files
    /// let ofStory = try await client.stories(id).linkedFiles.all()     // a story's linked files
    /// ```
    ///
    /// Every operation takes a ``LinkedFile/Shape`` that says what comes back. With none, it is ``LinkedFile/Slim``. Pass `.full`
    /// for ``LinkedFile/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of linked files, as ``LinkedFile/Slim`` values. Options are as in ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<LinkedFile.OrderField>? = nil
        ) async throws -> Page<LinkedFile.Slim> {
            try await list(.slim, limit: limit, order: order)
        }

        /// One page of linked files, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each linked file, such as `.full`.
        ///   - limit: How many linked files a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the linked files are ordered. The API's default applies when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: LinkedFile.Shape<Model>,
            limit: Int? = nil,
            order: Order<LinkedFile.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == LinkedFile.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of linked files, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<LinkedFile.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
            try await list(FieldShape<Model, LinkedFile.Field>(model), limit: limit, order: order)
        }

        /// The page of ``LinkedFile/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<LinkedFile.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of linked files that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each linked file. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: LinkedFile.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == LinkedFile.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of linked files that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
            try await list(after: cursor, FieldShape<Model, LinkedFile.Field>(model))
        }

        /// Every linked file, as ``LinkedFile/Slim`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<LinkedFile.OrderField>? = nil
        ) -> PageSequence<LinkedFile.Slim> {
            all(.slim, limit: limit, order: order)
        }

        /// Every linked file, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: LinkedFile.Shape<Model>,
            limit: Int? = nil,
            order: Order<LinkedFile.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == LinkedFile.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every linked file, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<LinkedFile.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
            all(FieldShape<Model, LinkedFile.Field>(model), limit: limit, order: order)
        }

        private func firstPage<Model>(
            _ shape: LinkedFile.Shape<Model>,
            limit: Int?,
            order: Order<LinkedFile.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == LinkedFile.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Stories.ByID {
    /// The story's linked files. See ``LinkedFile/Listing``.
    public var linkedFiles: LinkedFile.Listing {
        LinkedFile.Listing(client: client, path: "/stories/\(self.id.rawValue)/linked-files")
    }
}
