import Foundation

extension Label {
    /// A list of labels, paged by cursor: all the workspace's labels, or those of one epic or story.
    ///
    /// ```swift
    /// let labels = try await client.labels.list()                 // the workspace's labels
    /// let ofEpic = try await client.epics(id).labels.list()       // an epic's labels
    /// let ofStory = try await client.stories(id).labels.all()     // a story's labels
    /// ```
    ///
    /// Every operation returns a ``Label/Full``, as the API does. Pass the type of a model of your own to
    /// ask for fewer fields.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of labels, as ``Label/Full`` values. Options are as in ``list(_:limit:order:archived:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Label.OrderField>? = nil,
            archived: Label.ArchivedFilter? = nil
        ) async throws -> Page<Label.Full> {
            try await list(.full, limit: limit, order: order, archived: archived)
        }

        /// One page of labels, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each label.
        ///   - limit: How many labels a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the labels are ordered. The API's default applies when `nil`.
        ///   - archived: Whether archived labels are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when the epic or story the list belongs to does not exist.
        public func list<Model>(
            _ shape: Label.Shape<Model>,
            limit: Int? = nil,
            order: Order<Label.OrderField>? = nil,
            archived: Label.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Label.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, archived: archived))
        }

        /// One page of labels, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Label.OrderField>? = nil,
            archived: Label.ArchivedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
            try await list(FieldShape<Model, Label.Field>(model), limit: limit, order: order, archived: archived)
        }

        /// The page of ``Label/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Label.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of labels that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each label. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Label.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Label.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, archived: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of labels that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
            try await list(after: cursor, FieldShape<Model, Label.Field>(model))
        }

        /// Every label, as ``Label/Full`` values. Options are as in ``all(_:limit:order:archived:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Label.OrderField>? = nil,
            archived: Label.ArchivedFilter? = nil
        ) -> PageSequence<Label.Full> {
            all(.full, limit: limit, order: order, archived: archived)
        }

        /// Every label, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Label.Shape<Model>,
            limit: Int? = nil,
            order: Order<Label.OrderField>? = nil,
            archived: Label.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Label.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, archived: archived)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every label, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Label.OrderField>? = nil,
            archived: Label.ArchivedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Label.Field, Model.ID == Label.ID {
            all(FieldShape<Model, Label.Field>(model), limit: limit, order: order, archived: archived)
        }

        private func firstPage<Model>(
            _ shape: Label.Shape<Model>,
            limit: Int?,
            order: Order<Label.OrderField>?,
            archived: Label.ArchivedFilter?
        ) throws -> PageRequest<Model> where Model.ID == Label.ID {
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

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Epics.ByID {
    /// The epic's labels. See ``Label/Listing``.
    public var labels: Label.Listing {
        Label.Listing(client: client, path: "/epics/\(self.id.rawValue)/labels")
    }
}

extension Iterations.ByID {
    /// The labels on the iteration itself, not the ones on its stories. An iteration carries labels of its own. The V4
    /// API reads them here but cannot set them, because the iteration update has no label field. See ``Label/Listing``.
    public var labels: Label.Listing {
        Label.Listing(client: client, path: "/iterations/\(self.id.rawValue)/labels")
    }
}

extension Stories.ByID {
    /// The story's labels. See ``Label/Listing``.
    public var labels: Label.Listing {
        Label.Listing(client: client, path: "/stories/\(self.id.rawValue)/labels")
    }
}
