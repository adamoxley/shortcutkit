import Foundation

extension Commit {
    /// A list of commits, paged by cursor: all the workspace's commits, or those of one repository or story.
    ///
    /// ```swift
    /// let commits = try await client.commits.list()                      // the workspace's commits
    /// let ofStory = try await client.stories(id).commits.all()            // a story's commits
    /// ```
    ///
    /// Every operation takes a ``Commit/Shape`` that says what comes back. With none, it is ``Commit/Slim``. Pass `.full`
    /// for ``Commit/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of commits, as ``Commit/Slim`` values. Options are as in ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Commit.OrderField>? = nil
        ) async throws -> Page<Commit.Slim> {
            try await list(.slim, limit: limit, order: order)
        }

        /// One page of commits, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each commit, such as `.full`.
        ///   - limit: How many commits a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the commits are ordered. The API's default applies when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Commit.Shape<Model>,
            limit: Int? = nil,
            order: Order<Commit.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == Commit.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of commits, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Commit.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == Commit.Field, Model.ID == Commit.ID {
            try await list(FieldShape<Model, Commit.Field>(model), limit: limit, order: order)
        }

        /// The page of ``Commit/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Commit.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of commits that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each commit. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Commit.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Commit.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of commits that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Commit.Field, Model.ID == Commit.ID {
            try await list(after: cursor, FieldShape<Model, Commit.Field>(model))
        }

        /// Every commit, as ``Commit/Slim`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Commit.OrderField>? = nil
        ) -> PageSequence<Commit.Slim> {
            all(.slim, limit: limit, order: order)
        }

        /// Every commit, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Commit.Shape<Model>,
            limit: Int? = nil,
            order: Order<Commit.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == Commit.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every commit, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Commit.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == Commit.Field, Model.ID == Commit.ID {
            all(FieldShape<Model, Commit.Field>(model), limit: limit, order: order)
        }

        private func firstPage<Model>(
            _ shape: Commit.Shape<Model>,
            limit: Int?,
            order: Order<Commit.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == Commit.ID {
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

extension Repositories.ByID {
    /// The repository's commits. See ``Commit/Listing``.
    public var commits: Commit.Listing {
        Commit.Listing(client: client, path: "/repositories/\(self.id.rawValue)/commits")
    }
}

extension Stories.ByID {
    /// The story's commits. See ``Commit/Listing``.
    public var commits: Commit.Listing {
        Commit.Listing(client: client, path: "/stories/\(self.id.rawValue)/commits")
    }
}
