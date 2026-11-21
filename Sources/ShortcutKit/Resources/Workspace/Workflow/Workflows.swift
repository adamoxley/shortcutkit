import Foundation

extension ShortcutClient {
    /// Operations on workflows.
    public var workflows: Workflows {
        Workflows(client: self)
    }
}

/// Operations on workflows, reached through ``ShortcutClient/workflows``.
///
/// The lists are called on `client.workflows`. An operation on one workflow is called on
/// `client.workflows(id)`, which names the workflow once, as the path does. The states, teams and stories of a workflow are
/// listed on `client.workflows(id).states`, `.teams` and `.stories`, and a team's workflows on
/// `client.teams(id).workflows`.
///
/// Every operation that returns a workflow takes a ``Workflow/Shape`` that says what comes back. With none, it is
/// ``Workflow/Summary``. Pass `.full` for ``Workflow/Full``, or the type of a model of your own.
public struct Workflows: Sendable {
    let client: ShortcutClient

    /// The operations on one workflow.
    ///
    /// ```swift
    /// let workflow = try await client.workflows(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The workflow. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Workflow.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Workflow.Listing {
        Workflow.Listing(client: client, path: "/workflows")
    }

    // MARK: - List

    /// One page of the workspace's workflows, as ``Workflow/Summary`` values. See ``Workflow/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Workflow.OrderField>? = nil
    ) async throws -> Page<Workflow.Summary> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's workflows. See ``Workflow/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: Workflow.Shape<Model>,
        limit: Int? = nil,
        order: Order<Workflow.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == Workflow.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's workflows, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Workflow.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == Workflow.Field, Model.ID == Workflow.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``Workflow/Summary`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Workflow.Summary> {
        try await listing.list(after: cursor)
    }

    /// The page of workflows that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Workflow.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Workflow.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of workflows that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Workflow.Field, Model.ID == Workflow.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every workflow in the workspace, as ``Workflow/Summary`` values. See ``Workflow/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Workflow.OrderField>? = nil
    ) -> PageSequence<Workflow.Summary> {
        listing.all(limit: limit, order: order)
    }

    /// Every workflow in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Workflow.Shape<Model>,
        limit: Int? = nil,
        order: Order<Workflow.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == Workflow.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every workflow in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Workflow.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == Workflow.Field, Model.ID == Workflow.ID {
        listing.all(model, limit: limit, order: order)
    }
}

extension Workflows {
    /// The operations on one workflow, from ``Workflows/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Workflow.ID

        /// The workflow, as a ``Workflow/Summary``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such workflow.
        public func get() async throws -> Workflow.Summary {
            try await get(.summary)
        }

        /// The workflow.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such workflow, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Workflow.Shape<Model>) async throws -> Model where Model.ID == Workflow.ID {
            try await client.perform(GetWorkflowRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The workflow, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Workflow.Field, Model.ID == Workflow.ID {
            try await get(FieldShape<Model, Workflow.Field>(model))
        }
    }
}
