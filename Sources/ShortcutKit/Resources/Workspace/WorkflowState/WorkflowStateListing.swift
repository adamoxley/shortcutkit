import Foundation

extension WorkflowState {
    /// A list of workflow states, paged by cursor: all the workspace's workflow states, or those of one workflow.
    ///
    /// ```swift
    /// let states = try await client.workflowStates.list()               // every state in the workspace
    /// let ofWorkflow = try await client.workflows(id).states.all()       // a workflow's states
    /// ```
    ///
    /// Every operation takes a ``WorkflowState/Shape`` that says what comes back. With none, it is ``WorkflowState/Summary``. Pass `.full`
    /// for ``WorkflowState/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of workflow states, as ``WorkflowState/Summary`` values. Options are as in ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<WorkflowState.OrderField>? = nil
        ) async throws -> Page<WorkflowState.Summary> {
            try await list(.summary, limit: limit, order: order)
        }

        /// One page of workflow states, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each workflow state, such as `.full`.
        ///   - limit: How many workflow states a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the workflow states are ordered. The API's default applies when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: WorkflowState.Shape<Model>,
            limit: Int? = nil,
            order: Order<WorkflowState.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == WorkflowState.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of workflow states, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<WorkflowState.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == WorkflowState.Field, Model.ID == WorkflowState.ID {
            try await list(FieldShape<Model, WorkflowState.Field>(model), limit: limit, order: order)
        }

        /// The page of ``WorkflowState/Summary`` values that follows one.
        public func list(after cursor: String) async throws -> Page<WorkflowState.Summary> {
            try await list(after: cursor, .summary)
        }

        /// The page of workflow states that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each workflow state. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: WorkflowState.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == WorkflowState.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of workflow states that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == WorkflowState.Field, Model.ID == WorkflowState.ID {
            try await list(after: cursor, FieldShape<Model, WorkflowState.Field>(model))
        }

        /// Every workflow state, as ``WorkflowState/Summary`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<WorkflowState.OrderField>? = nil
        ) -> PageSequence<WorkflowState.Summary> {
            all(.summary, limit: limit, order: order)
        }

        /// Every workflow state, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: WorkflowState.Shape<Model>,
            limit: Int? = nil,
            order: Order<WorkflowState.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == WorkflowState.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every workflow state, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<WorkflowState.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == WorkflowState.Field, Model.ID == WorkflowState.ID {
            all(FieldShape<Model, WorkflowState.Field>(model), limit: limit, order: order)
        }

        private func firstPage<Model>(
            _ shape: WorkflowState.Shape<Model>,
            limit: Int?,
            order: Order<WorkflowState.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == WorkflowState.ID {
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

extension Workflows.ByID {
    /// The workflow's states. See ``WorkflowState/Listing``.
    public var states: WorkflowState.Listing {
        WorkflowState.Listing(client: client, path: "/workflows/\(self.id.rawValue)/states")
    }
}
