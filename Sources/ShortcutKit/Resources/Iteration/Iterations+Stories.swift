import Foundation

extension Iterations.ByID {
    /// The stories in the iteration.
    ///
    /// ```swift
    /// for try await story in client.iterations(id).stories.all() {
    ///     print(story.name)
    /// }
    /// ```
    ///
    /// An iteration's own `stories` field, on ``Iteration/Full``, holds the first few only.
    public var stories: IterationStories {
        IterationStories(client: client, iteration: self.id)
    }

    /// The operations on the stories in one iteration, from ``Iterations/ByID/stories``.
    ///
    /// Every operation returns a ``Story/Full``, as the API does. Pass the type of a model of your own to
    /// ask for fewer fields.
    public struct IterationStories: Sendable {
        let client: ShortcutClient
        let iteration: Iteration.ID

        // MARK: - List

        /// One page of the iteration's stories, as ``Story/Full`` values. Options are as in
        /// ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Story.OrderField>? = nil,
            archived: Story.ArchivedFilter? = nil
        ) async throws -> Page<Story.Full> {
            try await list(.full, limit: limit, order: order, archived: archived)
        }

        /// One page of the iteration's stories, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each story.
        ///   - limit: How many stories a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the stories are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived stories are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such iteration.
        public func list<Model>(
            _ shape: Story.Shape<Model>,
            limit: Int? = nil,
            order: Order<Story.OrderField>? = nil,
            archived: Story.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Story.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of the iteration's stories, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Story.OrderField>? = nil,
            archived: Story.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Story.Field, Model.ID == Story.ID {
            try await list(FieldShape<Model, Story.Field>(model), limit: limit, order: order, archived: archived)
        }

        /// The page of ``Story/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Story.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of stories that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each story. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Story.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Story.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of stories that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Story.Field, Model.ID == Story.ID {
            try await list(after: cursor, FieldShape<Model, Story.Field>(model))
        }

        // MARK: - All

        /// Every story in the iteration, as ``Story/Full`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Story.OrderField>? = nil,
            archived: Story.ArchivedFilter? = nil
        ) -> PageSequence<Story.Full> {
            all(.full, limit: limit, order: order, archived: archived)
        }

        /// Every story in the iteration, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Story.Shape<Model>,
            limit: Int? = nil,
            order: Order<Story.OrderField>? = nil,
            archived: Story.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Story.ID {
            do {
                let request: PageRequest<Model> = try firstPage(
                    shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every story in the iteration, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Story.OrderField>? = nil,
            archived: Story.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Story.Field, Model.ID == Story.ID {
            all(FieldShape<Model, Story.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
            _ shape: Story.Shape<Model>,
            limit: Int?,
            order: Order<Story.OrderField>?,
            archived: Story.ArchivedFilter?
        ) throws -> PageRequest<Model> where Model.ID == Story.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let archived {
                parameters.append(archived.queryItem)
            }

            return PageRequest(
                path: "/iterations/\(iteration.rawValue)/stories",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
