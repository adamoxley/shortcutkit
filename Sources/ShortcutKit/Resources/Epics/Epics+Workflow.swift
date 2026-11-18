import Foundation

extension ShortcutClient {
    /// Operations on the epic workflow, which belongs to the workspace and not to any one epic.
    public var epicWorkflow: EpicWorkflow {
        EpicWorkflow(client: self)
    }
}

/// Operations on the epic workflow, reached through ``ShortcutClient/epicWorkflow``.
///
/// The workflow itself is read with ``get(_:)``. Its states are listed with ``states``.
///
/// The workflow has no slim form in the API, so ``get()`` returns ``Epic/Workflow/Full``. Pass `.fields([...])` for
/// ``Epic/Workflow/Selection`` with only the fields you name, or a model type of your own.
public struct EpicWorkflow: Sendable {
    let client: ShortcutClient

    /// The operations on the workflow's states.
    public var states: States {
        States(client: client)
    }

    /// The workflow, as a ``Epic/Workflow/Full``.
    public func get() async throws -> Epic.Workflow.Full {
        try await get(.full)
    }

    /// The workflow, with its default state and its states.
    ///
    /// - Parameter shape: What to return, such as `.full` or `.fields([.defaultState])`.
    /// - Throws: ``ShortcutError/decoding(_:)`` when the response leaves out a field the shape's model needs.
    public func get<Model>(_ shape: Epic.Workflow.Shape<Model>) async throws -> Model
    where Model.ID == Epic.Workflow.ID {
        try await client.perform(GetEpicWorkflowRequest<Model>(fields: shape.fields)).entity
    }

    /// The workflow, as a model that declares its own fields.
    public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
    where Model.Field == Epic.Workflow.Field, Model.ID == Epic.Workflow.ID {
        try await get(FieldShape<Model, Epic.Workflow.Field>(model))
    }
}

extension EpicWorkflow {
    /// The operations on the epic workflow's states, from ``EpicWorkflow/states``.
    ///
    /// Every operation takes an ``Epic/State/Shape`` that says what comes back. With none, it is ``Epic/State/Slim``.
    /// Pass `.full` for ``Epic/State/Full``, or `.fields([...])` for ``Epic/State/Selection`` with only the fields you
    /// name.
    public struct States: Sendable {
        let client: ShortcutClient

        // MARK: - List

        /// One page of the workflow's states, as ``Epic/State/Slim`` values. Options are as in
        /// ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Epic.State.OrderField>? = nil
        ) async throws -> Page<Epic.State.Slim> {
            try await list(.slim, limit: limit, order: order)
        }

        /// One page of the workflow's states, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
        /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its cursor
        /// already stands for the first page's limit and order.
        ///
        /// - Parameters:
        ///   - shape: What to return for each state, such as `.full` or `.fields([.position])`.
        ///   - limit: How many states a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default applies when
        ///     `nil`.
        ///   - order: How the states are ordered. The API's default applies when `nil`.
        /// - Returns: The states on the page, and the cursor for the next page if there is one.
        public func list<Model>(
            _ shape: Epic.State.Shape<Model>,
            limit: Int? = nil,
            order: Order<Epic.State.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == Epic.State.ID {
            try await client.perform(try Self.firstPage(shape, limit: limit, order: order))
        }

        /// One page of states, as a model that declares its own fields. Options are as in ``list(_:limit:order:)``.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Epic.State.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == Epic.State.Field, Model.ID == Epic.State.ID {
            try await list(FieldShape<Model, Epic.State.Field>(model), limit: limit, order: order)
        }

        /// The page of ``Epic/State/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Epic.State.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of states that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each state. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Epic.State.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Epic.State.ID {
            let first: PageRequest<Model> = try Self.firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of states that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Epic.State.Field, Model.ID == Epic.State.ID {
            try await list(after: cursor, FieldShape<Model, Epic.State.Field>(model))
        }

        // MARK: - All

        /// Every state, as ``Epic/State/Slim`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Epic.State.OrderField>? = nil
        ) -> PageSequence<Epic.State.Slim> {
            all(.slim, limit: limit, order: order)
        }

        /// Every state, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        ///
        /// - Parameters:
        ///   - shape: What to return for each state, such as `.full` or `.fields([.position])`.
        ///   - limit: How many states each page holds, from 1 to 100. A value outside that range makes the sequence
        ///     throw ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
        ///   - order: How the states are ordered. The API's default applies when `nil`.
        public func all<Model>(
            _ shape: Epic.State.Shape<Model>,
            limit: Int? = nil,
            order: Order<Epic.State.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == Epic.State.ID {
            do {
                let request: PageRequest<Model> = try Self.firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every state, as a model that declares its own fields. Options are as in ``all(_:limit:order:)``.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Epic.State.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == Epic.State.Field, Model.ID == Epic.State.ID {
            all(FieldShape<Model, Epic.State.Field>(model), limit: limit, order: order)
        }

        private static func firstPage<Model>(
            _ shape: Epic.State.Shape<Model>,
            limit: Int?,
            order: Order<Epic.State.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == Epic.State.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(path: "/epic-workflow/states", parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}
