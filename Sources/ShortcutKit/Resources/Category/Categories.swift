import Foundation

extension ShortcutClient {
    /// Operations on categories.
    public var categories: Categories {
        Categories(client: self)
    }
}

/// Operations on categories, reached through ``ShortcutClient/categories``.
///
/// `create` and the lists are called on `client.categories`. An operation on one category is called on
/// `client.categories(id)`, which names the category once, as the path does. The objectives in a category are listed on
/// `client.categories(id).objectives`, and an objective's categories on `client.objectives(id).categories`.
///
/// Every operation that returns a category takes a ``Category/Shape`` that says what comes back. With none, it is
/// ``Category/Slim``. Pass `.full` for ``Category/Full``, or the type of a model of your own.
public struct Categories: Sendable {
    let client: ShortcutClient

    /// The operations on one category.
    ///
    /// ```swift
    /// let category = try await client.categories(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The category. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Category.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Category.Listing {
        Category.Listing(client: client, path: "/categories")
    }

    // MARK: - List

    /// One page of the workspace's categories, as ``Category/Slim`` values. See ``Category/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Category.OrderField>? = nil,
        archived: Category.ArchivedFilter? = nil
    ) async throws -> Page<Category.Slim> {
        try await listing.list(limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's categories. See ``Category/Listing/list(_:limit:order:archived:)``.
    public func list<Model>(
        _ shape: Category.Shape<Model>,
        limit: Int? = nil,
        order: Order<Category.OrderField>? = nil,
        archived: Category.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Category.ID {
        try await listing.list(shape, limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's categories, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Category.OrderField>? = nil,
        archived: Category.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
        try await listing.list(model, limit: limit, order: order, archived: archived)
    }

    /// The page of ``Category/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Category.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of categories that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Category.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Category.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of categories that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every category in the workspace, as ``Category/Slim`` values. See ``Category/Listing/all(_:limit:order:archived:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Category.OrderField>? = nil,
        archived: Category.ArchivedFilter? = nil
    ) -> PageSequence<Category.Slim> {
        listing.all(limit: limit, order: order, archived: archived)
    }

    /// Every category in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Category.Shape<Model>,
        limit: Int? = nil,
        order: Order<Category.OrderField>? = nil,
        archived: Category.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Category.ID {
        listing.all(shape, limit: limit, order: order, archived: archived)
    }

    /// Every category in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Category.OrderField>? = nil,
        archived: Category.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Category.Field, Model.ID == Category.ID {
        listing.all(model, limit: limit, order: order, archived: archived)
    }

    // MARK: - Create

    /// Creates a category and returns it as a ``Category/Slim``. See ``create(_:_:)``.
    public func create(_ category: Category.Create) async throws -> Category.Slim {
        try await create(category, .slim)
    }

    /// Creates a category and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - category: The category to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ category: Category.Create,
        _ shape: Category.Shape<Model>
    ) async throws -> Model where Model.ID == Category.ID {
        let violations = category.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateCategoryRequest<Model>(category: category, fields: shape.fields)).entity
    }

    /// Creates a category and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ category: Category.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Category.Field, Model.ID == Category.ID {
        try await create(category, FieldShape<Model, Category.Field>(model))
    }
}

extension Categories {
    /// The operations on one category, from ``Categories/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Category.ID

        /// The category, as a ``Category/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such category.
        public func get() async throws -> Category.Slim {
            try await get(.slim)
        }

        /// The category.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such category, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Category.Shape<Model>) async throws -> Model where Model.ID == Category.ID {
            try await client.perform(GetCategoryRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The category, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Category.Field, Model.ID == Category.ID {
            try await get(FieldShape<Model, Category.Field>(model))
        }

        /// Updates the category and returns it as a ``Category/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Category.Update) async throws -> Category.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the category and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such category.
        public func update<Model>(
            with update: Category.Update,
            _ shape: Category.Shape<Model>
        ) async throws -> Model where Model.ID == Category.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateCategoryRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the category and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Category.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Category.Field, Model.ID == Category.ID {
            try await self.update(with: update, FieldShape<Model, Category.Field>(model))
        }

        /// Deletes the category.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such category.
        public func delete() async throws {
            try await client.perform(DeleteCategoryRequest(id: id))
        }
    }
}
