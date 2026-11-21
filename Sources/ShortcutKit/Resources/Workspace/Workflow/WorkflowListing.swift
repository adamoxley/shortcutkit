import Foundation

extension Workflow {
    /// A list of workflows, paged by cursor: all the workspace's workflows, or those of one team.
    ///
    /// ```swift
    /// let workflows = try await client.workflows.list()               // the workspace's workflows
    /// let ofTeam = try await client.teams(id).workflows.all()          // a team's workflows
    /// ```
    ///
    /// Every operation takes a ``Workflow/Shape`` that says what comes back. With none, it is ``Workflow/Summary``. Pass `.full`
    /// for ``Workflow/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of workflows, as ``Workflow/Summary`` values. Options are as in ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Workflow.OrderField>? = nil
        ) async throws -> Page<Workflow.Summary> {
            try await list(.summary, limit: limit, order: order)
        }

        /// One page of workflows, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each workflow, such as `.full`.
        ///   - limit: How many workflows a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the workflows are ordered. The API's default applies when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: Workflow.Shape<Model>,
            limit: Int? = nil,
            order: Order<Workflow.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == Workflow.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of workflows, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Workflow.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == Workflow.Field, Model.ID == Workflow.ID {
            try await list(FieldShape<Model, Workflow.Field>(model), limit: limit, order: order)
        }

        /// The page of ``Workflow/Summary`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Workflow.Summary> {
            try await list(after: cursor, .summary)
        }

        /// The page of workflows that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each workflow. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Workflow.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Workflow.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of workflows that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Workflow.Field, Model.ID == Workflow.ID {
            try await list(after: cursor, FieldShape<Model, Workflow.Field>(model))
        }

        /// Every workflow, as ``Workflow/Summary`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Workflow.OrderField>? = nil
        ) -> PageSequence<Workflow.Summary> {
            all(.summary, limit: limit, order: order)
        }

        /// Every workflow, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Workflow.Shape<Model>,
            limit: Int? = nil,
            order: Order<Workflow.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == Workflow.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every workflow, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Workflow.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == Workflow.Field, Model.ID == Workflow.ID {
            all(FieldShape<Model, Workflow.Field>(model), limit: limit, order: order)
        }

        private func firstPage<Model>(
            _ shape: Workflow.Shape<Model>,
            limit: Int?,
            order: Order<Workflow.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == Workflow.ID {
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

extension Teams.ByID {
    /// The team's workflows. See ``Workflow/Listing``.
    public var workflows: Workflow.Listing {
        Workflow.Listing(client: client, path: "/teams/\(self.id.rawValue.uuidString.lowercased())/workflows")
    }
}
