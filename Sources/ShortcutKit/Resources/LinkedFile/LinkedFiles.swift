import Foundation

extension ShortcutClient {
    /// Operations on linked files.
    public var linkedFiles: LinkedFiles {
        LinkedFiles(client: self)
    }
}

/// Operations on linked files, reached through ``ShortcutClient/linkedFiles``.
///
/// `create` and the lists are called on `client.linkedFiles`. An operation on one linked file is called on
/// `client.linkedFiles(id)`, which names the linked file once, as the path does. The stories that use a linked file are listed
/// on `client.linkedFiles(id).stories`, and a story's linked files on `client.stories(id).linkedFiles`.
///
/// Every operation that returns a linked file takes a ``LinkedFile/Shape`` that says what comes back. With none, it is
/// ``LinkedFile/Slim``. Pass `.full` for ``LinkedFile/Full``, or the type of a model of your own.
public struct LinkedFiles: Sendable {
    let client: ShortcutClient

    /// The operations on one linked file.
    ///
    /// ```swift
    /// let file = try await client.linkedFiles(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The linked file. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: LinkedFile.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: LinkedFile.Listing {
        LinkedFile.Listing(client: client, path: "/linked-files")
    }

    // MARK: - List

    /// One page of the workspace's linked files, as ``LinkedFile/Slim`` values. See ``LinkedFile/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<LinkedFile.OrderField>? = nil
    ) async throws -> Page<LinkedFile.Slim> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's linked files. See ``LinkedFile/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: LinkedFile.Shape<Model>,
        limit: Int? = nil,
        order: Order<LinkedFile.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == LinkedFile.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's linked files, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<LinkedFile.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``LinkedFile/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<LinkedFile.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of linked files that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: LinkedFile.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == LinkedFile.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of linked files that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every linked file in the workspace, as ``LinkedFile/Slim`` values. See ``LinkedFile/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<LinkedFile.OrderField>? = nil
    ) -> PageSequence<LinkedFile.Slim> {
        listing.all(limit: limit, order: order)
    }

    /// Every linked file in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: LinkedFile.Shape<Model>,
        limit: Int? = nil,
        order: Order<LinkedFile.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == LinkedFile.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every linked file in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<LinkedFile.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
        listing.all(model, limit: limit, order: order)
    }

    // MARK: - Create

    /// Creates a linked file and returns it as a ``LinkedFile/Slim``. See ``create(_:_:)``.
    public func create(_ linkedFile: LinkedFile.Create) async throws -> LinkedFile.Slim {
        try await create(linkedFile, .slim)
    }

    /// Creates a linked file and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - linked file: The linked file to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ linkedFile: LinkedFile.Create,
        _ shape: LinkedFile.Shape<Model>
    ) async throws -> Model where Model.ID == LinkedFile.ID {
        let violations = linkedFile.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateLinkedFileRequest<Model>(linkedFile: linkedFile, fields: shape.fields))
            .entity
    }

    /// Creates a linked file and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ linkedFile: LinkedFile.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
        try await create(linkedFile, FieldShape<Model, LinkedFile.Field>(model))
    }
}

extension LinkedFiles {
    /// The operations on one linked file, from ``LinkedFiles/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: LinkedFile.ID

        /// The linked file, as a ``LinkedFile/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such linked file.
        public func get() async throws -> LinkedFile.Slim {
            try await get(.slim)
        }

        /// The linked file.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such linked file, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: LinkedFile.Shape<Model>) async throws -> Model where Model.ID == LinkedFile.ID {
            try await client.perform(GetLinkedFileRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The linked file, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
            try await get(FieldShape<Model, LinkedFile.Field>(model))
        }

        /// Updates the linked file and returns it as a ``LinkedFile/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: LinkedFile.Update) async throws -> LinkedFile.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the linked file and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such linked file.
        public func update<Model>(
            with update: LinkedFile.Update,
            _ shape: LinkedFile.Shape<Model>
        ) async throws -> Model where Model.ID == LinkedFile.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                UpdateLinkedFileRequest<Model>(id: id, update: update, fields: shape.fields)
            )
            .entity
        }

        /// Updates the linked file and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: LinkedFile.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == LinkedFile.Field, Model.ID == LinkedFile.ID {
            try await self.update(with: update, FieldShape<Model, LinkedFile.Field>(model))
        }

        /// Deletes the linked file.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such linked file.
        public func delete() async throws {
            try await client.perform(DeleteLinkedFileRequest(id: id))
        }
    }
}
