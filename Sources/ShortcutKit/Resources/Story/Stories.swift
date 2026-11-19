import Foundation

extension ShortcutClient {
    /// Operations on stories.
    public var stories: Stories {
        Stories(client: self)
    }
}

/// Operations on stories, reached through ``ShortcutClient/stories``.
///
/// `create` is called on `client.stories`. An operation on one story is called on `client.stories(id)`, which names
/// the story once, as the path does.
///
/// Every operation that returns a story takes a ``Story/Shape`` that says what comes back. With none, it is
/// ``Story/Slim``. Pass `.full` for ``Story/Full``, or the type of a model of your own. The shape also decides which
/// `fields` the request sends.
public struct Stories: Sendable {
    let client: ShortcutClient

    /// The operations on one story.
    ///
    /// ```swift
    /// let story = try await client.stories(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The story. Take it from a value that holds it, such as an epic's stories.
    public func callAsFunction(_ id: Story.ID) -> ByID {
        ByID(client: client, id: id)
    }

    /// Creates a story and returns it as a ``Story/Slim``. See ``create(_:_:)``.
    public func create(_ story: Story.Create) async throws -> Story.Slim {
        try await create(story, .slim)
    }

    /// Creates a story and returns it as it is afterwards.
    ///
    /// A name, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - story: The story to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ story: Story.Create,
        _ shape: Story.Shape<Model>
    ) async throws -> Model where Model.ID == Story.ID {
        let violations = story.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateStoryRequest<Model>(story: story, fields: shape.fields)).entity
    }

    /// Creates a story and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ story: Story.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Story.Field, Model.ID == Story.ID {
        try await create(story, FieldShape<Model, Story.Field>(model))
    }
}

extension Stories {
    /// The operations on one story, from ``Stories/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Story.ID

        /// The story, as a ``Story/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story.
        public func get() async throws -> Story.Slim {
            try await get(.slim)
        }

        /// The story.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Story.Shape<Model>) async throws -> Model where Model.ID == Story.ID {
            try await client.perform(GetStoryRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The story, as a model that declares its own fields.
        ///
        /// ```swift
        /// let story = try await client.stories(id).get(MyStory.self)
        /// ```
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Story.Field, Model.ID == Story.ID {
            try await get(FieldShape<Model, Story.Field>(model))
        }

        /// Updates the story and returns it as a ``Story/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Story.Update) async throws -> Story.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the story and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, description or external id outside the limits the API
        /// states throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - update: What to change. Every field you leave alone stays as it is.
        ///   - shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story.
        public func update<Model>(
            with update: Story.Update,
            _ shape: Story.Shape<Model>
        ) async throws -> Model where Model.ID == Story.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateStoryRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the story and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Story.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Story.Field, Model.ID == Story.ID {
            try await self.update(with: update, FieldShape<Model, Story.Field>(model))
        }

        /// Deletes the story.
        ///
        /// The API only deletes a story that is archived, unless `force` is set.
        ///
        /// - Parameter force: Deletes the story even if it is not archived.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story.
        public func delete(force: Bool = false) async throws {
            try await client.perform(DeleteStoryRequest(id: id, force: force))
        }
    }
}
