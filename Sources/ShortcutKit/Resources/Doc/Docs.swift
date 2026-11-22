import Foundation

extension ShortcutClient {
    /// Operations on docs.
    public var docs: Docs {
        Docs(client: self)
    }
}

/// Operations on docs, reached through ``ShortcutClient/docs``.
///
/// `create` and the lists are called on `client.docs`. An operation on one doc is called on
/// `client.docs(id)`, which names the doc once, as the path does. A doc's collections and followers are listed on
/// `client.docs(id).collections` and `client.docs(id).followers`, and docs are searched by title with
/// ``search(_:archived:createdByMe:followedByMe:limit:)``.
///
/// Every operation that returns a doc takes a ``Doc/Shape`` that says what comes back. With none, it is
/// ``Doc/Summary``. Pass `.full` for ``Doc/Full``, or the type of a model of your own.
public struct Docs: Sendable {
    let client: ShortcutClient

    /// The operations on one doc.
    ///
    /// ```swift
    /// let doc = try await client.docs(id).get(content: .markdown)
    /// ```
    ///
    /// - Parameter id: The doc. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Doc.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Doc.Listing {
        Doc.Listing(client: client, path: "/documents")
    }

    // MARK: - List

    /// One page of the workspace's docs, as ``Doc/Summary`` values. See ``Doc/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Doc.OrderField>? = nil,
        archived: Doc.ArchivedFilter? = nil
    ) async throws -> Page<Doc.Summary> {
        try await listing.list(limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's docs. See ``Doc/Listing/list(_:limit:order:archived:)``.
    public func list<Model>(
        _ shape: Doc.Shape<Model>,
        limit: Int? = nil,
        order: Order<Doc.OrderField>? = nil,
        archived: Doc.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Doc.ID {
        try await listing.list(shape, limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's docs, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Doc.OrderField>? = nil,
        archived: Doc.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Doc.Field, Model.ID == Doc.ID {
        try await listing.list(model, limit: limit, order: order, archived: archived)
    }

    /// The page of ``Doc/Summary`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Doc.Summary> {
        try await listing.list(after: cursor)
    }

    /// The page of docs that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Doc.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Doc.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of docs that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Doc.Field, Model.ID == Doc.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every doc in the workspace, as ``Doc/Summary`` values. See ``Doc/Listing/all(_:limit:order:archived:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Doc.OrderField>? = nil,
        archived: Doc.ArchivedFilter? = nil
    ) -> PageSequence<Doc.Summary> {
        listing.all(limit: limit, order: order, archived: archived)
    }

    /// Every doc in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Doc.Shape<Model>,
        limit: Int? = nil,
        order: Order<Doc.OrderField>? = nil,
        archived: Doc.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Doc.ID {
        listing.all(shape, limit: limit, order: order, archived: archived)
    }

    /// Every doc in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Doc.OrderField>? = nil,
        archived: Doc.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Doc.Field, Model.ID == Doc.ID {
        listing.all(model, limit: limit, order: order, archived: archived)
    }

    // MARK: - Create

    /// Creates a doc and returns it as a ``Doc/Summary``. See ``create(_:_:)``.
    public func create(_ doc: Doc.Create) async throws -> Doc.Summary {
        try await create(doc, .summary)
    }

    /// Creates a doc and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - doc: The doc to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ doc: Doc.Create,
        _ shape: Doc.Shape<Model>
    ) async throws -> Model where Model.ID == Doc.ID {
        let violations = doc.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateDocRequest<Model>(doc: doc, fields: shape.fields)).entity
    }

    /// Creates a doc and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ doc: Doc.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Doc.Field, Model.ID == Doc.ID {
        try await create(doc, FieldShape<Model, Doc.Field>(model))
    }
}

extension Docs {
    /// The operations on one doc, from ``Docs/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Doc.ID

        /// The doc, as a ``Doc/Full`` with its content in the format asked for. See ``get(_:content:)``.
        ///
        /// - Parameter content: The format to include the doc's content in. Only that format's property is filled.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such doc.
        public func get(content: Doc.ContentFormat) async throws -> Doc.Full {
            try await get(.full, content: content)
        }

        /// The doc.
        ///
        /// The API returns no content unless a format is named, so a get always names one.
        ///
        /// - Parameters:
        ///   - shape: What to return, such as `.full`.
        ///   - content: The format to include the doc's content in. Only that format's property is filled.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such doc, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(
            _ shape: Doc.Shape<Model>,
            content: Doc.ContentFormat
        ) async throws -> Model where Model.ID == Doc.ID {
            try await client.perform(GetDocRequest<Model>(id: id, content: content, fields: shape.fields)).entity
        }

        /// The doc, as a model that declares its own fields.
        public func get<Model: FieldsModel>(
            _ model: Model.Type,
            content: Doc.ContentFormat
        ) async throws -> Model where Model.Field == Doc.Field, Model.ID == Doc.ID {
            try await get(FieldShape<Model, Doc.Field>(model), content: content)
        }

        /// Adds the doc to a collection, keeping its other collections, and returns it as a ``Doc/Summary``. See
        /// ``add(to:_:)``.
        public func add(to collection: Collection.ID) async throws -> Doc.Summary {
            try await add(to: collection, .summary)
        }

        /// Adds the doc to a collection, keeping its other collections, and returns the doc as it is afterwards. It needs
        /// write access to the doc.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such doc or collection.
        public func add<Model>(
            to collection: Collection.ID,
            _ shape: Doc.Shape<Model>
        ) async throws -> Model where Model.ID == Doc.ID {
            try await client.perform(
                AddDocToCollectionRequest<Model>(doc: id, collection: collection, fields: shape.fields)
            ).entity
        }

        /// Removes the doc from a collection, keeping its other collections. It needs write access to the doc.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such doc or collection.
        public func remove(from collection: Collection.ID) async throws {
            try await client.perform(RemoveDocFromCollectionRequest(doc: id, collection: collection))
        }

        /// Updates the doc and returns it as a ``Doc/Summary`` afterwards. See ``update(with:_:)``.
        public func update(with update: Doc.Update) async throws -> Doc.Summary {
            try await self.update(with: update, .summary)
        }

        /// Updates the doc and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such doc.
        public func update<Model>(
            with update: Doc.Update,
            _ shape: Doc.Shape<Model>
        ) async throws -> Model where Model.ID == Doc.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateDocRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the doc and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Doc.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Doc.Field, Model.ID == Doc.ID {
            try await self.update(with: update, FieldShape<Model, Doc.Field>(model))
        }
    }
}
