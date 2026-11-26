import Foundation

extension ShortcutClient {
    /// Operations on entity templates.
    public var entityTemplates: EntityTemplates {
        EntityTemplates(client: self)
    }
}

/// Operations on entity templates, reached through ``ShortcutClient/entityTemplates``.
///
/// An entity template is Shortcut's story template: a name, and the story fields it stores. The API only stores and
/// manages them. It does not apply one: the V4 request that creates a story has no template option, so the Shortcut app
/// reads a template, fills in the new story's form, and creates the story as usual. Do the same: read
/// ``EntityTemplate/Full/storyContents`` into a ``Story/Create`` and pass it to ``Stories/create(_:)``. A story made
/// that way is not linked to the template.
///
/// `create` and the lists are called on `client.entityTemplates`. An operation on one template is called on
/// `client.entityTemplates(id)`, which names the template once, as the path does.
///
/// Every operation that returns a template takes a ``EntityTemplate/Shape`` that says what comes back. With none, it is
/// ``EntityTemplate/Full``. Pass `.full` for ``EntityTemplate/Full``, or the type of a model of your own.
public struct EntityTemplates: Sendable {
    let client: ShortcutClient

    /// The operations on one entity template.
    ///
    /// ```swift
    /// let template = try await client.entityTemplates(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The template. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: EntityTemplate.ID) -> ByID {
        ByID(client: client, id: id)
    }

    // MARK: - List

    /// One page of the workspace's entity templates, as ``EntityTemplate/Full`` values. See
    /// ``list(_:limit:order:)``.
    public func list(
        limit: Int? = nil,
        order: Order<EntityTemplate.OrderField>? = nil
    ) async throws -> Page<EntityTemplate.Full> {
        try await list(.full, limit: limit, order: order)
    }

    /// One page of the workspace's entity templates, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
    ///
    /// - Parameters:
    ///   - shape: What to return for each template.
    ///   - limit: How many templates a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    ///   - order: How the templates are ordered. The API only orders by `updated_at`. With no order, the newest
    ///     change comes first.
    public func list<Model>(
        _ shape: EntityTemplate.Shape<Model>,
        limit: Int? = nil,
        order: Order<EntityTemplate.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == EntityTemplate.ID {
        try await client.perform(try firstPage(shape, limit: limit, order: order))
    }

    /// One page of the workspace's entity templates, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<EntityTemplate.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
        try await list(FieldShape<Model, EntityTemplate.Field>(model), limit: limit, order: order)
    }

    /// The page of ``EntityTemplate/Full`` values that follows one.
    public func list(after cursor: String) async throws -> Page<EntityTemplate.Full> {
        try await list(after: cursor, .full)
    }

    /// The page of entity templates that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: EntityTemplate.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == EntityTemplate.ID {
        let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// The page of entity templates that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
        try await list(after: cursor, FieldShape<Model, EntityTemplate.Field>(model))
    }

    // MARK: - All

    /// Every entity template in the workspace, as ``EntityTemplate/Full`` values. See ``all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<EntityTemplate.OrderField>? = nil
    ) -> PageSequence<EntityTemplate.Full> {
        all(.full, limit: limit, order: order)
    }

    /// Every entity template in the workspace, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
    /// cursor, so they are never sent again, apart from `fields`.
    public func all<Model>(
        _ shape: EntityTemplate.Shape<Model>,
        limit: Int? = nil,
        order: Order<EntityTemplate.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == EntityTemplate.ID {
        do {
            let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// Every entity template in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<EntityTemplate.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
        all(FieldShape<Model, EntityTemplate.Field>(model), limit: limit, order: order)
    }

    private func firstPage<Model>(
        _ shape: EntityTemplate.Shape<Model>,
        limit: Int?,
        order: Order<EntityTemplate.OrderField>?
    ) throws -> PageRequest<Model> where Model.ID == EntityTemplate.ID {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        if let order {
            parameters += order.queryItems
        }

        return PageRequest(path: "/entity-templates", parameters: parameters, fields: shape.fields.queryItem)
    }

    // MARK: - Create

    /// Creates an entity template and returns it as an ``EntityTemplate/Full``. See ``create(_:_:)``.
    public func create(_ template: EntityTemplate.Create) async throws -> EntityTemplate.Full {
        try await create(template, .full)
    }

    /// Creates an entity template and returns it as it is afterwards.
    ///
    /// A name, description, checklist item or sub-task outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent. The API answers
    /// HTTP 422 (also ``ShortcutError/validation(fields:response:)``) when the story's contents name something that
    /// does not exist, such as an epic or an owner.
    ///
    /// - Parameters:
    ///   - template: The template to create.
    ///   - shape: What to return.
    public func create<Model>(
        _ template: EntityTemplate.Create,
        _ shape: EntityTemplate.Shape<Model>
    ) async throws -> Model where Model.ID == EntityTemplate.ID {
        let violations = template.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateEntityTemplateRequest<Model>(template: template, fields: shape.fields))
            .entity
    }

    /// Creates an entity template and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ template: EntityTemplate.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
        try await create(template, FieldShape<Model, EntityTemplate.Field>(model))
    }
}

extension EntityTemplates {
    /// The operations on one entity template, from ``EntityTemplates/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: EntityTemplate.ID

        /// The template, as an ``EntityTemplate/Full``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such template.
        public func get() async throws -> EntityTemplate.Full {
            try await get(.full)
        }

        /// The template.
        ///
        /// - Parameter shape: What to return.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such template, and
        ///   ``ShortcutError/decoding(_:)`` when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: EntityTemplate.Shape<Model>) async throws -> Model
        where Model.ID == EntityTemplate.ID {
            try await client.perform(GetEntityTemplateRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The template, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
            try await get(FieldShape<Model, EntityTemplate.Field>(model))
        }

        /// Updates the template and returns it as an ``EntityTemplate/Full`` afterwards. See ``update(with:_:)``.
        public func update(with update: EntityTemplate.Update) async throws -> EntityTemplate.Full {
            try await self.update(with: update, .full)
        }

        /// Updates the template and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, description, checklist item or sub-task outside the
        /// limits the API states throws ``ShortcutError/validation(fields:response:)``, naming each field, before
        /// anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such template.
        public func update<Model>(
            with update: EntityTemplate.Update,
            _ shape: EntityTemplate.Shape<Model>
        ) async throws -> Model where Model.ID == EntityTemplate.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                UpdateEntityTemplateRequest<Model>(id: id, update: update, fields: shape.fields)
            ).entity
        }

        /// Updates the template and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: EntityTemplate.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == EntityTemplate.Field, Model.ID == EntityTemplate.ID {
            try await self.update(with: update, FieldShape<Model, EntityTemplate.Field>(model))
        }

        /// Deletes the template.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such template.
        public func delete() async throws {
            try await client.perform(DeleteEntityTemplateRequest(id: id))
        }
    }
}
