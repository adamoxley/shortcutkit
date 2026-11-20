import Foundation

extension Epics.ByID {
    /// The operations on one epic's comments.
    ///
    /// ```swift
    /// for try await comment in client.epics(id).comments.all() {
    ///     print(comment.text ?? "deleted")
    /// }
    /// ```
    public var comments: Comments {
        Comments(client: client, epic: self.id)
    }

    /// The operations on one epic's comments, from ``Epics/ByID/comments``.
    ///
    /// The collection operations (`list`, `all`, `create`) are called on `client.epics(id).comments`. An operation on
    /// one comment is called on `client.epics(id).comments(commentID)`, which names the comment once, as the path does.
    ///
    /// `list` and `all` return the epic's top-level comments. The replies to a comment are read through
    /// ``Epics/ByID/Comments/ByID/replies``.
    ///
    /// Every operation takes an ``EpicComment/Shape`` that says what comes back. With none, it is
    /// ``EpicComment/Slim``. Pass `.full` for ``EpicComment/Full``, or the type of a model of your own.
    public struct Comments: Sendable {
        let client: ShortcutClient
        let epic: Epic.ID

        // MARK: - One comment

        /// The operations on one comment.
        ///
        /// - Parameter id: The comment. Take it from a list or from a value that holds it.
        public func callAsFunction(_ id: Comment.ID) -> ByID {
            ByID(client: client, epic: epic, id: id)
        }

        // MARK: - List

        /// One page of the epic's top-level comments, as ``EpicComment/Slim`` values. Options are as in
        /// ``list(_:limit:order:ids:)``.
        public func list(
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) async throws -> Page<EpicComment.Slim> {
            try await list(.slim, limit: limit, order: order, ids: ids)
        }

        /// One page of the epic's top-level comments, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each comment, such as `.full`.
        ///   - limit: How many comments a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the comments are ordered. The API's default applies when `nil`.
        ///   - ids: Only these comments are listed. An empty list throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        public func list<Model>(
            _ shape: EpicComment.Shape<Model>,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) async throws -> Page<Model> where Model.ID == Comment.ID? {
            try await client.perform(try firstPage(shape, limit: limit, order: order, ids: ids))
        }

        /// One page of the epic's top-level comments, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) async throws -> Page<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            try await list(FieldShape<Model, EpicComment.Field>(model), limit: limit, order: order, ids: ids)
        }

        /// The page of ``EpicComment/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<EpicComment.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of comments that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each comment. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: EpicComment.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Comment.ID? {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, ids: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of comments that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            try await list(after: cursor, FieldShape<Model, EpicComment.Field>(model))
        }

        // MARK: - All

        /// Every top-level comment of the epic, as ``EpicComment/Slim`` values. Options are as in
        /// ``all(_:limit:order:ids:)``.
        public func all(
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) -> PageSequence<EpicComment.Slim> {
            all(.slim, limit: limit, order: order, ids: ids)
        }

        /// Every top-level comment of the epic, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: EpicComment.Shape<Model>,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) -> PageSequence<Model> where Model.ID == Comment.ID? {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, ids: ids)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every top-level comment of the epic, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil,
            ids: [Comment.ID]? = nil
        ) -> PageSequence<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            all(FieldShape<Model, EpicComment.Field>(model), limit: limit, order: order, ids: ids)
        }

        // MARK: - Create

        /// Posts a comment, or a reply, on the epic and returns it as an ``EpicComment/Slim``. See ``create(_:_:)``.
        public func create(_ create: EpicComment.Create) async throws -> EpicComment.Slim {
            try await self.create(create, .slim)
        }

        /// Posts a comment, or a reply, on the epic.
        ///
        /// A text or external id outside the limits the API states throws
        /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - create: The text, and the comment it replies to if it is a reply.
        ///   - shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic, and
        ///   ``ShortcutError/validation(fields:response:)`` when the reply is to a reply, which the API rejects.
        public func create<Model>(
            _ create: EpicComment.Create,
            _ shape: EpicComment.Shape<Model>
        ) async throws -> Model where Model.ID == Comment.ID? {
            let violations = create.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                CreateEpicCommentRequest<Model>(epic: epic, comment: create, fields: shape.fields)
            ).entity
        }

        /// Posts a comment, or a reply, on the epic and returns it as a model that declares its own fields.
        public func create<Model: FieldsModel>(
            _ create: EpicComment.Create,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            try await self.create(create, FieldShape<Model, EpicComment.Field>(model))
        }

        private func firstPage<Model>(
            _ shape: EpicComment.Shape<Model>,
            limit: Int?,
            order: Order<EpicComment.OrderField>?,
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
                path: "/epics/\(epic.rawValue)/comments",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}

extension Epics.ByID.Comments {
    /// The operations on one comment, from ``Epics/ByID/Comments/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let epic: Epic.ID
        let id: Comment.ID

        /// The replies to the comment.
        ///
        /// ```swift
        /// for try await reply in client.epics(id).comments(commentID).replies.all() { ... }
        /// ```
        public var replies: Replies {
            Replies(client: client, epic: epic, comment: id)
        }

        /// The comment, as an ``EpicComment/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment.
        public func get() async throws -> EpicComment.Slim {
            try await get(.slim)
        }

        /// The comment.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: EpicComment.Shape<Model>) async throws -> Model
        where Model.ID == Comment.ID? {
            try await client.perform(GetEpicCommentRequest<Model>(epic: epic, comment: id, fields: shape.fields))
                .entity
        }

        /// The comment, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            try await get(FieldShape<Model, EpicComment.Field>(model))
        }

        /// Updates the comment and returns it as an ``EpicComment/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: EpicComment.Update) async throws -> EpicComment.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the comment and returns it as it is afterwards.
        ///
        /// A text outside the limit the API states throws ``ShortcutError/validation(fields:response:)``, naming the
        /// field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment.
        public func update<Model>(
            with update: EpicComment.Update,
            _ shape: EpicComment.Shape<Model>
        ) async throws -> Model where Model.ID == Comment.ID? {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                UpdateEpicCommentRequest<Model>(epic: epic, comment: id, update: update, fields: shape.fields)
            ).entity
        }

        /// Updates the comment and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: EpicComment.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            try await self.update(with: update, FieldShape<Model, EpicComment.Field>(model))
        }

        /// Deletes the comment.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such comment.
        public func delete() async throws {
            try await client.perform(DeleteEpicCommentRequest(epic: epic, comment: id))
        }
    }
}
