import Foundation

extension Stories.ByID {
    /// The operations on one story's comments.
    ///
    /// ```swift
    /// for try await comment in client.stories(id).comments.all() {
    ///     print(comment.text ?? "deleted")
    /// }
    /// ```
    public var comments: Comments {
        Comments(client: client, story: self.id)
    }

    /// The operations on one story's comments, from ``Stories/ByID/comments``.
    ///
    /// The collection operations (`list`, `all`, `create`) are called on `client.stories(id).comments`. An operation on
    /// one comment is called on `client.stories(id).comments(commentID)`, which names the comment once, as the path does.
    ///
    /// `list` and `all` return the story's top-level comments. The replies to a comment are read through
    /// ``Stories/ByID/Comments/ByID/replies``.
    ///
    /// Every operation returns a ``StoryComment/Full``, as the API does. Pass the type of a model of your own to
    /// ask for fewer fields.
    public struct Comments: Sendable {
        let client: ShortcutClient
        let story: Story.ID

        // MARK: - One comment

        /// The operations on one comment.
        ///
        /// - Parameter id: The comment. Take it from a list or from a value that holds it.
        public func callAsFunction(_ id: Comment.ID) -> ByID {
            ByID(client: client, story: story, id: id)
        }

        // MARK: - List

        /// One page of the story's top-level comments, as ``StoryComment/Full`` values. Options are as in
        /// ``list(_:limit:order:ids:)``.
        public func list(
            limit: Int? = nil,
            order: Order<StoryComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) async throws -> Page<StoryComment.Full> {
            try await list(.full, limit: limit, order: order, ids: ids)
        }

        /// One page of the story's top-level comments, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each comment.
        ///   - limit: How many comments a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the comments are ordered. The API's default applies when `nil`.
        ///   - ids: Only these comments are listed. An empty list throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        public func list<Model>(
            _ shape: StoryComment.Shape<Model>,
            limit: Int? = nil,
            order: Order<StoryComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) async throws -> Page<Model> where Model.ID == Comment.ID? {
            try await client.perform(try firstPage(shape, limit: limit, order: order, ids: ids))
        }

        /// One page of the story's top-level comments, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<StoryComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) async throws -> Page<Model> where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
            try await list(FieldShape<Model, StoryComment.Field>(model), limit: limit, order: order, ids: ids)
        }

        /// The page of ``StoryComment/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<StoryComment.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of comments that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each comment. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: StoryComment.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Comment.ID? {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, ids: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of comments that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
            try await list(after: cursor, FieldShape<Model, StoryComment.Field>(model))
        }

        // MARK: - All

        /// Every top-level comment of the story, as ``StoryComment/Full`` values. Options are as in
        /// ``all(_:limit:order:ids:)``.
        public func all(
            limit: Int? = nil,
            order: Order<StoryComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) -> PageSequence<StoryComment.Full> {
            all(.full, limit: limit, order: order, ids: ids)
        }

        /// Every top-level comment of the story, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: StoryComment.Shape<Model>,
            limit: Int? = nil,
            order: Order<StoryComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) -> PageSequence<Model> where Model.ID == Comment.ID? {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, ids: ids)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every top-level comment of the story, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<StoryComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) -> PageSequence<Model> where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
            all(FieldShape<Model, StoryComment.Field>(model), limit: limit, order: order, ids: ids)
        }

        // MARK: - Create

        /// Posts a comment, or a reply, on the story and returns it as a ``StoryComment/Full``. See ``create(_:_:)``.
        public func create(_ create: StoryComment.Create) async throws -> StoryComment.Full {
            try await self.create(create, .full)
        }

        /// Posts a comment, or a reply, on the story.
        ///
        /// A text or external id outside the limits the API states throws
        /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - create: The text, and the comment it replies to if it is a reply.
        ///   - shape: What to return.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story, and
        ///   ``ShortcutError/validation(fields:response:)`` when the reply is to a reply, which the API rejects.
        public func create<Model>(
            _ create: StoryComment.Create,
            _ shape: StoryComment.Shape<Model>
        ) async throws -> Model where Model.ID == Comment.ID? {
            let violations = create.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                CreateCommentRequest<Model>(story: story, comment: create, fields: shape.fields)
            ).entity
        }

        /// Posts a comment, or a reply, on the story and returns it as a model that declares its own fields.
        public func create<Model: FieldsModel>(
            _ create: StoryComment.Create,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
            try await self.create(create, FieldShape<Model, StoryComment.Field>(model))
        }

        private func firstPage<Model>(
            _ shape: StoryComment.Shape<Model>,
            limit: Int?,
            order: Order<StoryComment.OrderField>?,
            ids: [Comment.ID]?
        ) throws -> PageRequest<Model> where Model.ID == Comment.ID? {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let ids {
                guard !ids.isEmpty else {
                    throw ShortcutError.validation(
                        fields: [.init(name: "ids", reason: "must not be empty")], response: nil)
                }

                parameters.append(
                    URLQueryItem(name: "ids", value: ids.map { String($0.rawValue) }.joined(separator: ",")))
            }

            return PageRequest(
                path: "/stories/\(story.rawValue)/comments",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}

extension Stories.ByID.Comments {
    /// The operations on one comment, from ``Stories/ByID/Comments/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let story: Story.ID
        let id: Comment.ID

        /// The replies to the comment.
        ///
        /// ```swift
        /// for try await reply in client.stories(id).comments(commentID).replies.all() { ... }
        /// ```
        public var replies: Replies {
            Replies(client: client, story: story, comment: id)
        }

        /// The comment, as a ``StoryComment/Full``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment.
        public func get() async throws -> StoryComment.Full {
            try await get(.full)
        }

        /// The comment.
        ///
        /// - Parameter shape: What to return.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: StoryComment.Shape<Model>) async throws -> Model
        where Model.ID == Comment.ID? {
            try await client.perform(GetCommentRequest<Model>(story: story, comment: id, fields: shape.fields))
                .entity
        }

        /// The comment, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
            try await get(FieldShape<Model, StoryComment.Field>(model))
        }

        /// Updates the comment and returns it as a ``StoryComment/Full`` afterwards. See ``update(with:_:)``.
        public func update(with update: StoryComment.Update) async throws -> StoryComment.Full {
            try await self.update(with: update, .full)
        }

        /// Updates the comment and returns it as it is afterwards.
        ///
        /// A text outside the limit the API states throws ``ShortcutError/validation(fields:response:)``, naming the
        /// field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment.
        public func update<Model>(
            with update: StoryComment.Update,
            _ shape: StoryComment.Shape<Model>
        ) async throws -> Model where Model.ID == Comment.ID? {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                UpdateCommentRequest<Model>(story: story, comment: id, update: update, fields: shape.fields)
            ).entity
        }

        /// Updates the comment and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: StoryComment.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
            try await self.update(with: update, FieldShape<Model, StoryComment.Field>(model))
        }

        /// Deletes the comment.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment.
        public func delete() async throws {
            try await client.perform(DeleteCommentRequest(story: story, comment: id))
        }
    }
}
