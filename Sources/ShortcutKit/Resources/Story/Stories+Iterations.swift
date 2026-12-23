import Foundation

extension Stories.ByID {
    /// The iterations the story has been in.
    ///
    /// ```swift
    /// for try await item in client.stories(id).iterations.all() {
    ///     print("\(item.name): \(item.startDate) to \(item.endDate)")
    /// }
    /// ```
    ///
    /// The story's own `iterations` field, on ``Story/Full``, holds ten at most.
    public var iterations: StoryIterations {
        StoryIterations(client: client, story: self.id)
    }

    /// The operations on the iterations of one story, from ``Stories/ByID/iterations``.
    ///
    /// Every operation returns a ``Iteration/Full``, as the API does. Pass the type of a model of your own to
    /// ask for fewer fields.
    public struct StoryIterations: Sendable {
        let client: ShortcutClient
        let story: Story.ID

        // MARK: - List

        /// One page of the story's iterations, as ``Iteration/Full`` values. Options are as in
        /// ``list(_:limit:order:filter:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) async throws -> Page<Iteration.Full> {
            try await list(.full, limit: limit, order: order, filter: filter)
        }

        /// One page of the story's iterations, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each iteration.
        ///   - limit: How many iterations a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the iterations are ordered. The API's default applies when `nil`.
        ///   - filter: Which iterations are listed. The API's only value is ``Iteration/ListFilter/all``, and it does
        ///     not say what is listed without it.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story.
        public func list<Model>(
            _ shape: Iteration.Shape<Model>,
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Iteration.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, filter: filter))
        }

        /// One page of the story's iterations, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
            try await list(FieldShape<Model, Iteration.Field>(model), limit: limit, order: order, filter: filter)
        }

        /// The page of ``Iteration/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Iteration.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of iterations that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each iteration. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Iteration.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Iteration.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, filter: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of iterations that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
            try await list(after: cursor, FieldShape<Model, Iteration.Field>(model))
        }

        // MARK: - All

        /// Every iteration of the story, as ``Iteration/Full`` values. Options are as in
        /// ``all(_:limit:order:filter:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) -> PageSequence<Iteration.Full> {
            all(.full, limit: limit, order: order, filter: filter)
        }

        /// Every iteration of the story, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Iteration.Shape<Model>,
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Iteration.ID {
            do {
                let request: PageRequest<Model> = try firstPage(
                    shape, limit: limit, order: order, filter: filter)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every iteration of the story, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
            all(FieldShape<Model, Iteration.Field>(model), limit: limit, order: order, filter: filter)
        }

        private func firstPage<Model>(
            _ shape: Iteration.Shape<Model>,
            limit: Int?,
            order: Order<Iteration.OrderField>?,
            filter: Iteration.ListFilter?
        ) throws -> PageRequest<Model> where Model.ID == Iteration.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let filter {
                parameters.append(filter.queryItem)
            }

            return PageRequest(
                path: "/stories/\(story.rawValue)/iterations",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
