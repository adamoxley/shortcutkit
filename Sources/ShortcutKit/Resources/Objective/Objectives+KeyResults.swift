import Foundation

extension Objectives.ByID {
    /// The key results in the objective.
    ///
    /// ```swift
    /// for try await keyResult in client.objectives(id).keyResults.all() {
    ///     print(keyResult.name)
    /// }
    /// ```
    public var keyResults: ObjectiveKeyResults {
        ObjectiveKeyResults(client: client, objective: self.id)
    }

    /// The operations on the key results in one objective, from ``Objectives/ByID/keyResults``.
    ///
    /// Every operation returns an ``KeyResult/Full``, as the API does. Pass the type of a
    /// model of your own to ask for other fields.
    public struct ObjectiveKeyResults: Sendable {
        let client: ShortcutClient
        let objective: Objective.ID

        // MARK: - List

        /// One page of the objective's key results, as ``KeyResult/Full`` values. Options are as in
        /// ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<KeyResult.OrderField>? = nil
        ) async throws -> Page<KeyResult.Full> {
            try await list(.full, limit: limit, order: order)
        }

        /// One page of the objective's key results, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each key result, such as `.full`.
        ///   - limit: How many key results a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the key results are ordered. The API's default applies when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such objective.
        public func list<Model>(
            _ shape: KeyResult.Shape<Model>,
            limit: Int? = nil,
            order: Order<KeyResult.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == KeyResult.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of the objective's key results, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<KeyResult.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == KeyResult.Field, Model.ID == KeyResult.ID {
            try await list(FieldShape<Model, KeyResult.Field>(model), limit: limit, order: order)
        }

        /// The page of ``KeyResult/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<KeyResult.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of key results that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each key result. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: KeyResult.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == KeyResult.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of key results that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == KeyResult.Field, Model.ID == KeyResult.ID {
            try await list(after: cursor, FieldShape<Model, KeyResult.Field>(model))
        }

        // MARK: - All

        /// Every key result in the objective, as ``KeyResult/Full`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<KeyResult.OrderField>? = nil
        ) -> PageSequence<KeyResult.Full> {
            all(.full, limit: limit, order: order)
        }

        /// Every key result in the objective, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: KeyResult.Shape<Model>,
            limit: Int? = nil,
            order: Order<KeyResult.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == KeyResult.ID {
            do {
                let request: PageRequest<Model> = try firstPage(
                    shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every key result in the objective, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<KeyResult.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == KeyResult.Field, Model.ID == KeyResult.ID {
            all(FieldShape<Model, KeyResult.Field>(model), limit: limit, order: order)
        }

        private func firstPage<Model>(
            _ shape: KeyResult.Shape<Model>,
            limit: Int?,
            order: Order<KeyResult.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == KeyResult.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(
                path: "/objectives/\(objective.rawValue)/key-results",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
