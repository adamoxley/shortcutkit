import Foundation

extension ShortcutClient {
    /// Operations on workflow states.
    public var workflowStates: WorkflowStates {
        WorkflowStates(client: self)
    }
}

/// Operations on workflow states, reached through ``ShortcutClient/workflowStates``.
///
/// The lists are called on `client.workflowStates`. An operation on one workflow state is called on
/// `client.workflowStates(id)`, which names the workflow state once, as the path does. The states of one workflow are listed on
/// `client.workflows(id).states`, and the stories in a state on `client.workflowStates(id).stories`.
///
/// Every operation that returns a workflow state takes a ``WorkflowState/Shape`` that says what comes back. With none, it is
/// ``WorkflowState/Summary``. Pass `.full` for ``WorkflowState/Full``, or the type of a model of your own.
public struct WorkflowStates: Sendable {
    let client: ShortcutClient

    /// The operations on one workflow state.
    ///
    /// ```swift
    /// let state = try await client.workflowStates(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The workflow state. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: WorkflowState.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: WorkflowState.Listing {
        WorkflowState.Listing(client: client, path: "/workflow-states")
    }

    // MARK: - List

    /// One page of the workspace's workflow states, as ``WorkflowState/Summary`` values. See ``WorkflowState/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<WorkflowState.OrderField>? = nil
    ) async throws -> Page<WorkflowState.Summary> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's workflow states. See ``WorkflowState/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: WorkflowState.Shape<Model>,
        limit: Int? = nil,
        order: Order<WorkflowState.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == WorkflowState.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's workflow states, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<WorkflowState.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == WorkflowState.Field, Model.ID == WorkflowState.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``WorkflowState/Summary`` values that follows one.
    public func list(after cursor: String) async throws -> Page<WorkflowState.Summary> {
        try await listing.list(after: cursor)
    }

    /// The page of workflow states that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: WorkflowState.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == WorkflowState.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of workflow states that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == WorkflowState.Field, Model.ID == WorkflowState.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every workflow state in the workspace, as ``WorkflowState/Summary`` values. See ``WorkflowState/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<WorkflowState.OrderField>? = nil
    ) -> PageSequence<WorkflowState.Summary> {
        listing.all(limit: limit, order: order)
    }

    /// Every workflow state in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: WorkflowState.Shape<Model>,
        limit: Int? = nil,
        order: Order<WorkflowState.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == WorkflowState.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every workflow state in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<WorkflowState.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == WorkflowState.Field, Model.ID == WorkflowState.ID {
        listing.all(model, limit: limit, order: order)
    }
}

extension WorkflowStates {
    /// The operations on one workflow state, from ``WorkflowStates/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: WorkflowState.ID

        /// The workflow state, as a ``WorkflowState/Summary``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such workflow state.
        public func get() async throws -> WorkflowState.Summary {
            try await get(.summary)
        }

        /// The workflow state.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such workflow state, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: WorkflowState.Shape<Model>) async throws -> Model
        where Model.ID == WorkflowState.ID {
            try await client.perform(GetWorkflowStateRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The workflow state, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == WorkflowState.Field, Model.ID == WorkflowState.ID {
            try await get(FieldShape<Model, WorkflowState.Field>(model))
        }
    }
}
