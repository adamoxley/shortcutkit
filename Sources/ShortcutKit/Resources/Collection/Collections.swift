import Foundation

extension ShortcutClient {
    /// Operations on collections.
    public var collections: Collections {
        Collections(client: self)
    }
}

/// Operations on collections, reached through ``ShortcutClient/collections``.
///
/// `create` and the lists are called on `client.collections`. An operation on one collection is called on
/// `client.collections(id)`, which names the collection once, as the path does. A collection can be favorited and unfavorited
/// with `client.collections(id).favorite()` and `.unfavorite()`.
///
/// Every operation that returns a collection takes a ``Collection/Shape`` that says what comes back. With none, it is
/// ``Collection/Slim``. Pass `.full` for ``Collection/Full``, or the type of a model of your own.
public struct Collections: Sendable {
    let client: ShortcutClient

    /// The operations on one collection.
    ///
    /// ```swift
    /// let collection = try await client.collections(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The collection. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Collection.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Collection.Listing {
        Collection.Listing(client: client, path: "/collections")
    }

    // MARK: - List

    /// One page of the workspace's collections, as ``Collection/Slim`` values. See ``Collection/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Collection.OrderField>? = nil,
        filter: Collection.Filter? = nil
    ) async throws -> Page<Collection.Slim> {
        try await listing.list(limit: limit, order: order, filter: filter)
    }

    /// One page of the workspace's collections. See ``Collection/Listing/list(_:limit:order:filter:)``.
    public func list<Model>(
        _ shape: Collection.Shape<Model>,
        limit: Int? = nil,
        order: Order<Collection.OrderField>? = nil,
        filter: Collection.Filter? = nil
    ) async throws -> Page<Model> where Model.ID == Collection.ID {
        try await listing.list(shape, limit: limit, order: order, filter: filter)
    }

    /// One page of the workspace's collections, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Collection.OrderField>? = nil,
        filter: Collection.Filter? = nil
    ) async throws -> Page<Model> where Model.Field == Collection.Field, Model.ID == Collection.ID {
        try await listing.list(model, limit: limit, order: order, filter: filter)
    }

    /// The page of ``Collection/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Collection.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of collections that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Collection.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Collection.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of collections that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Collection.Field, Model.ID == Collection.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every collection in the workspace, as ``Collection/Slim`` values. See ``Collection/Listing/all(_:limit:order:filter:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Collection.OrderField>? = nil,
        filter: Collection.Filter? = nil
    ) -> PageSequence<Collection.Slim> {
        listing.all(limit: limit, order: order, filter: filter)
    }

    /// Every collection in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Collection.Shape<Model>,
        limit: Int? = nil,
        order: Order<Collection.OrderField>? = nil,
        filter: Collection.Filter? = nil
    ) -> PageSequence<Model> where Model.ID == Collection.ID {
        listing.all(shape, limit: limit, order: order, filter: filter)
    }

    /// Every collection in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Collection.OrderField>? = nil,
        filter: Collection.Filter? = nil
    ) -> PageSequence<Model> where Model.Field == Collection.Field, Model.ID == Collection.ID {
        listing.all(model, limit: limit, order: order, filter: filter)
    }

    // MARK: - Create

    /// Creates a collection and returns it as a ``Collection/Slim``. See ``create(_:_:)``.
    public func create(_ collection: Collection.Create) async throws -> Collection.Slim {
        try await create(collection, .slim)
    }

    /// Creates a collection and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - collection: The collection to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ collection: Collection.Create,
        _ shape: Collection.Shape<Model>
    ) async throws -> Model where Model.ID == Collection.ID {
        let violations = collection.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateCollectionRequest<Model>(collection: collection, fields: shape.fields))
            .entity
    }

    /// Creates a collection and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ collection: Collection.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Collection.Field, Model.ID == Collection.ID {
        try await create(collection, FieldShape<Model, Collection.Field>(model))
    }
}

extension Collections {
    /// The operations on one collection, from ``Collections/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Collection.ID

        /// The collection, as a ``Collection/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such collection.
        public func get() async throws -> Collection.Slim {
            try await get(.slim)
        }

        /// The collection.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such collection, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Collection.Shape<Model>) async throws -> Model where Model.ID == Collection.ID {
            try await client.perform(GetCollectionRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The collection, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Collection.Field, Model.ID == Collection.ID {
            try await get(FieldShape<Model, Collection.Field>(model))
        }

        /// Marks the collection as a favorite of the current member and returns it as a ``Collection/Slim``. See
        /// ``favorite(_:)``.
        public func favorite() async throws -> Collection.Slim {
            try await favorite(.slim)
        }

        /// Marks the collection as a favorite of the current member and returns it as it is afterwards.
        ///
        /// - Parameter shape: What to return, such as `.full`, whose `favorited` is then `true`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such collection.
        public func favorite<Model>(_ shape: Collection.Shape<Model>) async throws -> Model
        where Model.ID == Collection.ID {
            try await client.perform(FavoriteCollectionRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// Removes the collection from the current member's favorites.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such collection.
        public func unfavorite() async throws {
            try await client.perform(UnfavoriteCollectionRequest(id: id))
        }
    }
}
