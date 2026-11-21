import Foundation

extension Branch {
    /// A list of branches, paged by cursor: all the workspace's branches, or those of one repository or story.
    ///
    /// ```swift
    /// let branches = try await client.branches.list()                    // the workspace's branches
    /// let ofStory = try await client.stories(id).branches.all()           // a story's branches
    /// ```
    ///
    /// Every operation takes a ``Branch/Shape`` that says what comes back. With none, it is ``Branch/Slim``. Pass `.full`
    /// for ``Branch/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of branches, as ``Branch/Slim`` values. Options are as in ``list(_:limit:order:deleted:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Branch.OrderField>? = nil,
            deleted: Branch.DeletedFilter? = nil
        ) async throws -> Page<Branch.Slim> {
            try await list(.slim, limit: limit, order: order, deleted: deleted)
        }

        /// One page of branches, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each branch, such as `.full`.
        ///   - limit: How many branches a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the branches are ordered. The API's default applies when `nil`.
        ///   - deleted: Whether deleted branches are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Branch.Shape<Model>,
            limit: Int? = nil,
            order: Order<Branch.OrderField>? = nil,
            deleted: Branch.DeletedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Branch.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, deleted: deleted))
        }

        /// One page of branches, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Branch.OrderField>? = nil,
            deleted: Branch.DeletedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Branch.Field, Model.ID == Branch.ID {
            try await list(FieldShape<Model, Branch.Field>(model), limit: limit, order: order, deleted: deleted)
        }

        /// The page of ``Branch/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Branch.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of branches that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each branch. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Branch.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Branch.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, deleted: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of branches that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Branch.Field, Model.ID == Branch.ID {
            try await list(after: cursor, FieldShape<Model, Branch.Field>(model))
        }

        /// Every branch, as ``Branch/Slim`` values. Options are as in ``all(_:limit:order:deleted:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Branch.OrderField>? = nil,
            deleted: Branch.DeletedFilter? = nil
        ) -> PageSequence<Branch.Slim> {
            all(.slim, limit: limit, order: order, deleted: deleted)
        }

        /// Every branch, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Branch.Shape<Model>,
            limit: Int? = nil,
            order: Order<Branch.OrderField>? = nil,
            deleted: Branch.DeletedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Branch.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, deleted: deleted)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every branch, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Branch.OrderField>? = nil,
            deleted: Branch.DeletedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Branch.Field, Model.ID == Branch.ID {
            all(FieldShape<Model, Branch.Field>(model), limit: limit, order: order, deleted: deleted)
        }

        private func firstPage<Model>(
            _ shape: Branch.Shape<Model>,
            limit: Int?,
            order: Order<Branch.OrderField>?,
            deleted: Branch.DeletedFilter?
        ) throws -> PageRequest<Model> where Model.ID == Branch.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let deleted {
                parameters.append(deleted.queryItem)
            }

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Repositories.ByID {
    /// The repository's branches. See ``Branch/Listing``.
    public var branches: Branch.Listing {
        Branch.Listing(client: client, path: "/repositories/\(self.id.rawValue)/branches")
    }
}

extension Stories.ByID {
    /// The story's branches. See ``Branch/Listing``.
    public var branches: Branch.Listing {
        Branch.Listing(client: client, path: "/stories/\(self.id.rawValue)/branches")
    }
}
