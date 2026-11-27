import Foundation

extension Iterations {
    static let currentPath = "/iterations/current"

    /// The iterations in progress for the signed-in member.
    ///
    /// ```swift
    /// for try await iteration in client.iterations.current.all() {
    ///     print(iteration.name)
    /// }
    /// ```
    ///
    /// An iteration is current when it has started and one of the teams the member belongs to is associated with it.
    /// They come back sorted by start date, then end date, then id.
    ///
    /// When no iteration is current the API answers HTTP 404, not an empty list, and every operation here throws
    /// ``ShortcutError/notFound(_:)`` with its message: "The authenticated user is not associated with any teams that
    /// have a currently started iteration."
    public var current: Current {
        Current(client: client)
    }

    /// The operations on the current iterations, from ``Iterations/current``.
    ///
    /// Every operation returns an ``Iteration/Full``, as the API does. Pass the type of a model of your own to ask for
    /// fewer fields.
    public struct Current: Sendable {
        let client: ShortcutClient

        /// One page of iterations, as ``Iteration/Full`` values. Options are as in ``list(_:limit:order:filter:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) async throws -> Page<Iteration.Full> {
            try await list(.full, limit: limit, order: order, filter: filter)
        }

        /// One page of iterations, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
        /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its cursor already
        /// stands for the first page's limit, order and filter.
        ///
        /// - Parameters:
        ///   - shape: What to return for each iteration.
        ///   - limit: How many iterations a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
        ///   - order: How the iterations are ordered. The API's default applies when `nil`.
        ///   - filter: Which iterations are listed. The API's only value is Iteration/ListFilter/all, and it does not say what is listed without it.
        /// - Returns: The iterations on the page, and the cursor for the next page if there is one.
        public func list<Model>(
            _ shape: Iteration.Shape<Model>,
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Iteration.ID {
            try await client.perform(
                Iterations.firstPage(shape, path: Iterations.currentPath, limit: limit, order: order, filter: filter))
        }

        /// One page of iterations, as a model that declares its own fields. Options are as in
        /// ``list(_:limit:order:filter:)``.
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
        public func list<Model>(after cursor: String, _ shape: Iteration.Shape<Model>) async throws -> Page<Model>
        where Model.ID == Iteration.ID {
            let first: PageRequest<Model> = try Iterations.firstPage(
                shape, path: Iterations.currentPath, limit: nil, order: nil, filter: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of iterations that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(after cursor: String, _ model: Model.Type) async throws -> Page<Model>
        where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
            try await list(after: cursor, FieldShape<Model, Iteration.Field>(model))
        }

        /// Every iteration, as ``Iteration/Full`` values. Options are as in ``all(_:limit:order:filter:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) -> PageSequence<Iteration.Full> {
            all(.full, limit: limit, order: order, filter: filter)
        }

        /// Every iteration, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
        /// so they are never sent again, apart from `fields`. Stopping early fetches no more pages than were needed, an
        /// error on any page ends the sequence, and cancelling the task stops it fetching. It does not say whether what it
        /// produced is the complete list.
        ///
        /// - Parameters:
        ///   - shape: What to return for each iteration.
        ///   - limit: How many iterations each page holds, from 1 to 100. A value outside that range makes the sequence throw
        ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
        ///   - order: How the iterations are ordered. The API's default applies when `nil`.
        ///   - filter: Which iterations are listed. The API's only value is Iteration/ListFilter/all, and it does not say what is listed without it.
        public func all<Model>(
            _ shape: Iteration.Shape<Model>,
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Iteration.ID {
            do {
                let request: PageRequest<Model> = try Iterations.firstPage(
                    shape, path: Iterations.currentPath, limit: limit, order: order, filter: filter)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every iteration, as a model that declares its own fields. Options are as in ``all(_:limit:order:filter:)``.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Iteration.OrderField>? = nil,
            filter: Iteration.ListFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
            all(FieldShape<Model, Iteration.Field>(model), limit: limit, order: order, filter: filter)
        }
    }
}
