import Foundation

extension Project {
    /// A list of projects, paged by cursor: all the workspace's projects, or those of one workflow.
    ///
    /// ```swift
    /// let projects = try await client.projects.list()                 // the workspace's projects
    /// let ofWorkflow = try await client.workflows(id).projects.all()    // a workflow's projects
    /// ```
    ///
    /// Every operation takes a ``Project/Shape`` that says what comes back. With none, it is ``Project/Slim``. Pass `.full`
    /// for ``Project/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of projects, as ``Project/Slim`` values. Options are as in ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Project.OrderField>? = nil,
            archived: Project.ArchivedFilter? = nil
        ) async throws -> Page<Project.Slim> {
            try await list(.slim, limit: limit, order: order, archived: archived)
        }

        /// One page of projects, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each project, such as `.full`.
        ///   - limit: How many projects a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the projects are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived projects are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Project.Shape<Model>,
            limit: Int? = nil,
            order: Order<Project.OrderField>? = nil,
            archived: Project.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Project.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of projects, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Project.OrderField>? = nil,
            archived: Project.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Project.Field, Model.ID == Project.ID {
            try await list(FieldShape<Model, Project.Field>(model), limit: limit, order: order, archived: archived)
        }

        /// The page of ``Project/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Project.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of projects that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each project. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Project.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Project.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of projects that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Project.Field, Model.ID == Project.ID {
            try await list(after: cursor, FieldShape<Model, Project.Field>(model))
        }

        /// Every project, as ``Project/Slim`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Project.OrderField>? = nil,
            archived: Project.ArchivedFilter? = nil
        ) -> PageSequence<Project.Slim> {
            all(.slim, limit: limit, order: order, archived: archived)
        }

        /// Every project, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Project.Shape<Model>,
            limit: Int? = nil,
            order: Order<Project.OrderField>? = nil,
            archived: Project.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Project.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every project, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Project.OrderField>? = nil,
            archived: Project.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Project.Field, Model.ID == Project.ID {
            all(FieldShape<Model, Project.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
            _ shape: Project.Shape<Model>,
            limit: Int?,
            order: Order<Project.OrderField>?,
            archived: Project.ArchivedFilter?
        ) throws -> PageRequest<Model> where Model.ID == Project.ID {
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

extension Workflows.ByID {
    /// The projects that use the workflow. See ``Project/Listing``.
    public var projects: Project.Listing {
        Project.Listing(client: client, path: "/workflows/\(self.id.rawValue)/projects")
    }
}
