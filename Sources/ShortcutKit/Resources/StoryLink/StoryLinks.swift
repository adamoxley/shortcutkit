import Foundation

extension ShortcutClient {
    /// Operations on story links.
    public var storyLinks: StoryLinks {
        StoryLinks(client: self)
    }
}

/// Operations on story links, reached through ``ShortcutClient/storyLinks``.
///
/// `create` and the lists are called on `client.storyLinks`. An operation on one story link is called on
/// `client.storyLinks(id)`, which names the story link once, as the path does. The links of a story are listed on
/// `client.stories(id).storyLinks`.
///
/// Every operation that returns a story link takes a ``StoryLink/Shape`` that says what comes back. With none, it is
/// ``StoryLink/Full``. Pass `.full` for ``StoryLink/Full``, or the type of a model of your own.
public struct StoryLinks: Sendable {
    let client: ShortcutClient

    /// The operations on one story link.
    ///
    /// ```swift
    /// let link = try await client.storyLinks(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The story link. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: StoryLink.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: StoryLink.Listing {
        StoryLink.Listing(client: client, path: "/story-links")
    }

    // MARK: - List

    /// One page of the workspace's story links, as ``StoryLink/Full`` values. See ``StoryLink/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<StoryLink.OrderField>? = nil
    ) async throws -> Page<StoryLink.Full> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's story links. See ``StoryLink/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: StoryLink.Shape<Model>,
        limit: Int? = nil,
        order: Order<StoryLink.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == StoryLink.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's story links, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<StoryLink.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``StoryLink/Full`` values that follows one.
    public func list(after cursor: String) async throws -> Page<StoryLink.Full> {
        try await listing.list(after: cursor)
    }

    /// The page of story links that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: StoryLink.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == StoryLink.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of story links that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every story link in the workspace, as ``StoryLink/Full`` values. See ``StoryLink/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<StoryLink.OrderField>? = nil
    ) -> PageSequence<StoryLink.Full> {
        listing.all(limit: limit, order: order)
    }

    /// Every story link in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: StoryLink.Shape<Model>,
        limit: Int? = nil,
        order: Order<StoryLink.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == StoryLink.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every story link in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<StoryLink.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
        listing.all(model, limit: limit, order: order)
    }

    // MARK: - Create

    /// Creates a story link and returns it as a ``StoryLink/Full``. See ``create(_:_:)``.
    public func create(_ storyLink: StoryLink.Create) async throws -> StoryLink.Full {
        try await create(storyLink, .full)
    }

    /// Creates a story link and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - story link: The story link to create.
    ///   - shape: What to return.
    public func create<Model>(
        _ storyLink: StoryLink.Create,
        _ shape: StoryLink.Shape<Model>
    ) async throws -> Model where Model.ID == StoryLink.ID {
        let violations = storyLink.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateStoryLinkRequest<Model>(storyLink: storyLink, fields: shape.fields))
            .entity
    }

    /// Creates a story link and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ storyLink: StoryLink.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
        try await create(storyLink, FieldShape<Model, StoryLink.Field>(model))
    }
}

extension StoryLinks {
    /// The operations on one story link, from ``StoryLinks/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: StoryLink.ID

        /// The story link, as a ``StoryLink/Full``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story link.
        public func get() async throws -> StoryLink.Full {
            try await get(.full)
        }

        /// The story link.
        ///
        /// This route takes no `fields` filter, so the API always answers with the whole story link and the shape's model
        /// reads the fields it declares.
        ///
        /// - Parameter shape: What to return.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story link, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: StoryLink.Shape<Model>) async throws -> Model where Model.ID == StoryLink.ID {
            try await client.perform(GetStoryLinkRequest<Model>(id: id)).entity
        }

        /// The story link, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
            try await get(FieldShape<Model, StoryLink.Field>(model))
        }

        /// Updates the story link and returns it as a ``StoryLink/Full`` afterwards. See ``update(with:_:)``.
        public func update(with update: StoryLink.Update) async throws -> StoryLink.Full {
            try await self.update(with: update, .full)
        }

        /// Updates the story link and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story link.
        public func update<Model>(
            with update: StoryLink.Update,
            _ shape: StoryLink.Shape<Model>
        ) async throws -> Model where Model.ID == StoryLink.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateStoryLinkRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the story link and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: StoryLink.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
            try await self.update(with: update, FieldShape<Model, StoryLink.Field>(model))
        }

        /// Deletes the story link.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story link.
        public func delete() async throws {
            try await client.perform(DeleteStoryLinkRequest(id: id))
        }
    }
}
