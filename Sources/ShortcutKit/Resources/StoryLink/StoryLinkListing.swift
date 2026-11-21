import Foundation

extension StoryLink {
    /// A list of story links, paged by cursor: all the workspace's story links, or those of one story.
    ///
    /// ```swift
    /// let links = try await client.storyLinks.list()                  // the workspace's story links
    /// let ofStory = try await client.stories(id).storyLinks.all()      // a story's links
    /// ```
    ///
    /// Every operation takes a ``StoryLink/Shape`` that says what comes back. With none, it is ``StoryLink/Slim``. Pass `.full`
    /// for ``StoryLink/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of story links, as ``StoryLink/Slim`` values. Options are as in ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<StoryLink.OrderField>? = nil
        ) async throws -> Page<StoryLink.Slim> {
            try await list(.slim, limit: limit, order: order)
        }

        /// One page of story links, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each story link, such as `.full`.
        ///   - limit: How many story links a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the story links are ordered. The API's default applies when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: StoryLink.Shape<Model>,
            limit: Int? = nil,
            order: Order<StoryLink.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == StoryLink.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of story links, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<StoryLink.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
            try await list(FieldShape<Model, StoryLink.Field>(model), limit: limit, order: order)
        }

        /// The page of ``StoryLink/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<StoryLink.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of story links that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each story link. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: StoryLink.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == StoryLink.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of story links that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
            try await list(after: cursor, FieldShape<Model, StoryLink.Field>(model))
        }

        /// Every story link, as ``StoryLink/Slim`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<StoryLink.OrderField>? = nil
        ) -> PageSequence<StoryLink.Slim> {
            all(.slim, limit: limit, order: order)
        }

        /// Every story link, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: StoryLink.Shape<Model>,
            limit: Int? = nil,
            order: Order<StoryLink.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == StoryLink.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every story link, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<StoryLink.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
            all(FieldShape<Model, StoryLink.Field>(model), limit: limit, order: order)
        }

        private func firstPage<Model>(
            _ shape: StoryLink.Shape<Model>,
            limit: Int?,
            order: Order<StoryLink.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == StoryLink.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Stories.ByID {
    /// The story's links. See ``StoryLink/Listing``.
    public var storyLinks: StoryLink.Listing {
        StoryLink.Listing(client: client, path: "/stories/\(self.id.rawValue)/story-links")
    }
}
