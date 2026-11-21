import Foundation

extension PullRequest {
    /// A list of pull requests, paged by cursor: all the workspace's pull requests, or those of one repository, branch or story.
    ///
    /// ```swift
    /// let requests = try await client.pullRequests.list()                // the workspace's pull requests
    /// let ofStory = try await client.stories(id).pullRequests.all()       // a story's pull requests
    /// ```
    ///
    /// Every operation takes a ``PullRequest/Shape`` that says what comes back. With none, it is ``PullRequest/Summary``. Pass `.full`
    /// for ``PullRequest/Full``, or the type of a model of your own.
    public struct Listing: Sendable {
        let client: ShortcutClient
        let path: String

        /// One page of pull requests, as ``PullRequest/Summary`` values. Options are as in ``list(_:limit:order:closed:)``.
        public func list(
            limit: Int? = nil,
            order: Order<PullRequest.OrderField>? = nil,
            closed: PullRequest.ClosedFilter? = nil
        ) async throws -> Page<PullRequest.Summary> {
            try await list(.summary, limit: limit, order: order, closed: closed)
        }

        /// One page of pull requests, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each pull request, such as `.full`.
        ///   - limit: How many pull requests a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the pull requests are ordered. The API's default applies when `nil`.
        ///   - closed: Whether closed pull requests are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when what the list belongs to does not exist.
        public func list<Model>(
            _ shape: PullRequest.Shape<Model>,
            limit: Int? = nil,
            order: Order<PullRequest.OrderField>? = nil,
            closed: PullRequest.ClosedFilter? = nil
        ) async throws -> Page<Model> where Model.ID == PullRequest.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, closed: closed))
        }

        /// One page of pull requests, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<PullRequest.OrderField>? = nil,
            closed: PullRequest.ClosedFilter? = nil
        ) async throws -> Page<Model> where Model.Field == PullRequest.Field, Model.ID == PullRequest.ID {
            try await list(FieldShape<Model, PullRequest.Field>(model), limit: limit, order: order, closed: closed)
        }

        /// The page of ``PullRequest/Summary`` values that follows one.
        public func list(after cursor: String) async throws -> Page<PullRequest.Summary> {
            try await list(after: cursor, .summary)
        }

        /// The page of pull requests that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each pull request. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: PullRequest.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == PullRequest.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, closed: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of pull requests that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == PullRequest.Field, Model.ID == PullRequest.ID {
            try await list(after: cursor, FieldShape<Model, PullRequest.Field>(model))
        }

        /// Every pull request, as ``PullRequest/Summary`` values. Options are as in ``all(_:limit:order:closed:)``.
        public func all(
            limit: Int? = nil,
            order: Order<PullRequest.OrderField>? = nil,
            closed: PullRequest.ClosedFilter? = nil
        ) -> PageSequence<PullRequest.Summary> {
            all(.summary, limit: limit, order: order, closed: closed)
        }

        /// Every pull request, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: PullRequest.Shape<Model>,
            limit: Int? = nil,
            order: Order<PullRequest.OrderField>? = nil,
            closed: PullRequest.ClosedFilter? = nil
        ) -> PageSequence<Model> where Model.ID == PullRequest.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, closed: closed)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every pull request, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<PullRequest.OrderField>? = nil,
            closed: PullRequest.ClosedFilter? = nil
        ) -> PageSequence<Model> where Model.Field == PullRequest.Field, Model.ID == PullRequest.ID {
            all(FieldShape<Model, PullRequest.Field>(model), limit: limit, order: order, closed: closed)
        }

        private func firstPage<Model>(
            _ shape: PullRequest.Shape<Model>,
            limit: Int?,
            order: Order<PullRequest.OrderField>?,
            closed: PullRequest.ClosedFilter?
        ) throws -> PageRequest<Model> where Model.ID == PullRequest.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let closed {
                parameters.append(closed.queryItem)
            }

            return PageRequest(path: path, parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Repositories.ByID {
    /// The repository's pull requests. See ``PullRequest/Listing``.
    public var pullRequests: PullRequest.Listing {
        PullRequest.Listing(client: client, path: "/repositories/\(self.id.rawValue)/pull-requests")
    }
}

extension Branches.ByID {
    /// The branch's pull requests. See ``PullRequest/Listing``.
    public var pullRequests: PullRequest.Listing {
        PullRequest.Listing(client: client, path: "/branches/\(self.id.rawValue)/pull-requests")
    }
}

extension Stories.ByID {
    /// The story's pull requests. See ``PullRequest/Listing``.
    public var pullRequests: PullRequest.Listing {
        PullRequest.Listing(client: client, path: "/stories/\(self.id.rawValue)/pull-requests")
    }
}
