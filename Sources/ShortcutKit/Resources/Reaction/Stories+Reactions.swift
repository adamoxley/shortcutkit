import Foundation

extension Stories.ByID.Comments.ByID {
    /// The operations on the comment's reactions.
    ///
    /// ```swift
    /// let reaction = try await client.stories(id).comments(commentID).reactions.create(.init(emoji: ":tada:"))
    /// try await client.stories(id).comments(commentID).reactions(reaction.id).delete()
    /// ```
    ///
    /// An operation takes a ``Reaction/Shape``. With none, it returns ``Reaction/Slim``. Pass `.full` for
    /// ``Reaction/Full``, or the type of a model of your own.
    public var reactions: Reactions {
        Reactions(client: client, story: story, comment: id)
    }

    /// The operations on a comment's reactions, from ``Stories/ByID/Comments/ByID/reactions``.
    public struct Reactions: Sendable {
        let client: ShortcutClient
        let story: Story.ID
        let comment: Comment.ID

        /// The operations on one reaction.
        ///
        /// - Parameter id: The reaction. Take it from a list or from the reaction that `create` returned.
        public func callAsFunction(_ id: Reaction.ID) -> ByID {
            ByID(client: client, story: story, comment: comment, id: id)
        }

        // MARK: - List

        /// One page of the comment's reactions, as ``Reaction/Slim`` values. Options are as in
        /// ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Reaction.OrderField>? = nil
        ) async throws -> Page<Reaction.Slim> {
            try await list(.slim, limit: limit, order: order)
        }

        /// One page of the comment's reactions, the first or a later one.
        ///
        /// A later page, asked for with ``list(after:_:)``, takes no options: the API rejects a cursor sent with any
        /// parameter but `fields`.
        ///
        /// - Parameters:
        ///   - shape: What to return for each reaction, such as `.full`.
        ///   - limit: How many reactions a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the reactions are ordered. The API's default applies when `nil`.
        public func list<Model>(
            _ shape: Reaction.Shape<Model>,
            limit: Int? = nil,
            order: Order<Reaction.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == Reaction.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of the comment's reactions, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Reaction.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == Reaction.Field, Model.ID == Reaction.ID {
            try await list(FieldShape<Model, Reaction.Field>(model), limit: limit, order: order)
        }

        /// The page of ``Reaction/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Reaction.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of reactions that follows one. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Reaction.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Reaction.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of reactions that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Reaction.Field, Model.ID == Reaction.ID {
            try await list(after: cursor, FieldShape<Model, Reaction.Field>(model))
        }

        // MARK: - All

        /// Every reaction to the comment, as ``Reaction/Slim`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Reaction.OrderField>? = nil
        ) -> PageSequence<Reaction.Slim> {
            all(.slim, limit: limit, order: order)
        }

        /// Every reaction to the comment, fetched a page at a time as the sequence is read.
        public func all<Model>(
            _ shape: Reaction.Shape<Model>,
            limit: Int? = nil,
            order: Order<Reaction.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == Reaction.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every reaction to the comment, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Reaction.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == Reaction.Field, Model.ID == Reaction.ID {
            all(FieldShape<Model, Reaction.Field>(model), limit: limit, order: order)
        }

        // MARK: - Create

        /// Reacts to the comment and returns the reaction as a ``Reaction/Slim``. See ``create(_:_:)``.
        public func create(_ create: Reaction.Create) async throws -> Reaction.Slim {
            try await self.create(create, .slim)
        }

        /// Reacts to the comment.
        ///
        /// - Parameters:
        ///   - create: The emoji, as a short-code.
        ///   - shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story or comment.
        public func create<Model>(
            _ create: Reaction.Create,
            _ shape: Reaction.Shape<Model>
        ) async throws -> Model where Model.ID == Reaction.ID {
            try await client.perform(
                CreateReactionRequest<Model>(story: story, comment: comment, reaction: create, fields: shape.fields)
            ).entity
        }

        /// Reacts to the comment and returns the reaction as a model that declares its own fields.
        public func create<Model: FieldsModel>(
            _ create: Reaction.Create,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Reaction.Field, Model.ID == Reaction.ID {
            try await self.create(create, FieldShape<Model, Reaction.Field>(model))
        }

        private func firstPage<Model>(
            _ shape: Reaction.Shape<Model>,
            limit: Int?,
            order: Order<Reaction.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == Reaction.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(
                path: "/stories/\(story.rawValue)/comments/\(comment.rawValue)/reactions",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}

extension Stories.ByID.Comments.ByID.Reactions {
    /// The operations on one reaction, from ``Stories/ByID/Comments/ByID/Reactions/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let story: Story.ID
        let comment: Comment.ID
        let id: Reaction.ID

        /// Removes the reaction.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such reaction.
        public func delete() async throws {
            try await client.perform(DeleteReactionRequest(story: story, comment: comment, reaction: id))
        }
    }
}
