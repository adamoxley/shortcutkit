import Foundation

extension ShortcutClient {
    /// Operations on labels.
    public var labels: Labels {
        Labels(client: self)
    }
}

/// Operations on labels, reached through ``ShortcutClient/labels``.
///
/// `create` and the lists are called on `client.labels`. An operation on one label is called on
/// `client.labels(id)`, which names the label once, as the path does. The labels of an epic or a story are listed
/// through `client.epics(id).labels` and `client.stories(id).labels`.
///
/// Every operation that returns a label takes a ``Label/Shape`` that says what comes back. With none, it is
/// ``Label/Slim``. Pass `.full` for ``Label/Full``, or the type of a model of your own.
public struct Labels: Sendable {
    let client: ShortcutClient

    /// The operations on one label.
    ///
    /// ```swift
    /// let label = try await client.labels(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The label. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Label.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Label.Listing {
        Label.Listing(client: client, path: "/labels")
    }

    // MARK: - List

    /// One page of the workspace's labels, as ``Label/Slim`` values. See ``Label/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Label.OrderField>? = nil,
        archived: Label.ArchivedFilter? = nil
    ) async throws -> Page<Label.Slim> {
        try await listing.list(limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's labels. See ``Label/Listing/list(_:limit:order:archived:)``.
    public func list<Model>(
        _ shape: Label.Shape<Model>,
        limit: Int? = nil,
        order: Order<Label.OrderField>? = nil,
        archived: Label.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Label.ID {
        try await listing.list(shape, limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's labels, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Label.OrderField>? = nil,
        archived: Label.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
        try await listing.list(model, limit: limit, order: order, archived: archived)
    }

    /// The page of ``Label/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Label.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of labels that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Label.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Label.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of labels that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every label in the workspace, as ``Label/Slim`` values. See ``Label/Listing/all(_:limit:order:archived:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Label.OrderField>? = nil,
        archived: Label.ArchivedFilter? = nil
    ) -> PageSequence<Label.Slim> {
        listing.all(limit: limit, order: order, archived: archived)
    }

    /// Every label in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Label.Shape<Model>,
        limit: Int? = nil,
        order: Order<Label.OrderField>? = nil,
        archived: Label.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Label.ID {
        listing.all(shape, limit: limit, order: order, archived: archived)
    }

    /// Every label in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Label.OrderField>? = nil,
        archived: Label.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
        listing.all(model, limit: limit, order: order, archived: archived)
    }

    // MARK: - Create

    /// Creates a label and returns it as a ``Label/Slim``. See ``create(_:_:)``.
    public func create(_ label: Label.Create) async throws -> Label.Slim {
        try await create(label, .slim)
    }

    /// Creates a label and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - label: The label to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ label: Label.Create,
        _ shape: Label.Shape<Model>
    ) async throws -> Model where Model.ID == Label.ID {
        let violations = label.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateLabelRequest<Model>(label: label, fields: shape.fields)).entity
    }

    /// Creates a label and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ label: Label.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Label.Field, Model.ID == Label.ID {
        try await create(label, FieldShape<Model, Label.Field>(model))
    }
}

extension Labels {
    /// The operations on one label, from ``Labels/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Label.ID

        /// The label, as a ``Label/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such label.
        public func get() async throws -> Label.Slim {
            try await get(.slim)
        }

        /// The label.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such label, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Label.Shape<Model>) async throws -> Model where Model.ID == Label.ID {
            try await client.perform(GetLabelRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The label, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Label.Field, Model.ID == Label.ID {
            try await get(FieldShape<Model, Label.Field>(model))
        }

        /// Updates the label and returns it as a ``Label/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Label.Update) async throws -> Label.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the label and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such label.
        public func update<Model>(
            with update: Label.Update,
            _ shape: Label.Shape<Model>
        ) async throws -> Model where Model.ID == Label.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateLabelRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the label and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Label.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Label.Field, Model.ID == Label.ID {
            try await self.update(with: update, FieldShape<Model, Label.Field>(model))
        }

        /// Deletes the label.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such label.
        public func delete() async throws {
            try await client.perform(DeleteLabelRequest(id: id))
        }
    }
}
