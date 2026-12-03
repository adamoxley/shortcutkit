import Foundation

extension ShortcutClient {
    /// Operations on key results.
    public var keyResults: KeyResults {
        KeyResults(client: self)
    }
}

/// Operations on key results, reached through ``ShortcutClient/keyResults``.
///
/// The lists are called on `client.keyResults`, and an operation on one key result is called on
/// `client.keyResults(id)`. The key results of one objective are listed on `client.objectives(id).keyResults`.
///
/// Every operation that returns a key result takes a ``KeyResult/Shape`` that says what comes back. With none, it is
/// ``KeyResult/Full``. Pass `.full` for ``KeyResult/Full``, or the type of a model of your own.
public struct KeyResults: Sendable {
    let client: ShortcutClient

    /// The operations on one key result.
    ///
    /// ```swift
    /// let keyResult = try await client.keyResults(id).get()
    /// ```
    ///
    /// - Parameter id: The key result. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: KeyResult.ID) -> ByID {
        ByID(client: client, id: id)
    }

    // MARK: - List

    /// One page of the workspace's key results, as ``KeyResult/Full`` values. Options are as in
    /// ``list(_:limit:order:)``.
    public func list(
        limit: Int? = nil,
        order: Order<KeyResult.OrderField>? = nil
    ) async throws -> Page<KeyResult.Full> {
        try await list(.full, limit: limit, order: order)
    }

    /// One page of the workspace's key results, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any
    /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
    ///
    /// - Parameters:
    ///   - shape: What to return for each key result, such as `.full`.
    ///   - limit: How many key results a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    ///   - order: How the key results are ordered. The API's default applies when `nil`.
    public func list<Model>(
        _ shape: KeyResult.Shape<Model>,
        limit: Int? = nil,
        order: Order<KeyResult.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == KeyResult.ID {
        try await client.perform(try firstPage(shape, limit: limit, order: order))
    }

    /// One page of the workspace's key results, as a model that declares its own fields.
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

    /// Every key result in the workspace, as ``KeyResult/Full`` values. Options are as in ``all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<KeyResult.OrderField>? = nil
    ) -> PageSequence<KeyResult.Full> {
        all(.full, limit: limit, order: order)
    }

    /// Every key result in the workspace, fetched a page at a time as the sequence is read.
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

    /// Every key result in the workspace, as a model that declares its own fields.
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
            path: "/key-results",
            parameters: parameters,
            fields: shape.fields.queryItem
        )
    }
}

extension KeyResults {
    /// The operations on one key result, from ``KeyResults/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: KeyResult.ID

        /// The key result, as a ``KeyResult/Full``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such key result.
        public func get() async throws -> KeyResult.Full {
            try await get(.full)
        }

        /// The key result.
        ///
        /// - Parameter shape: What to return.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such key result, and
        ///   ``ShortcutError/decoding(_:)`` when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: KeyResult.Shape<Model>) async throws -> Model where Model.ID == KeyResult.ID {
            try await client.perform(GetKeyResultRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The key result, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == KeyResult.Field, Model.ID == KeyResult.ID {
            try await get(FieldShape<Model, KeyResult.Field>(model))
        }

        /// Updates the key result and returns it as a ``KeyResult/Full`` afterwards. See ``update(with:_:)``.
        public func update(with update: KeyResult.Update) async throws -> KeyResult.Full {
            try await self.update(with: update, .full)
        }

        /// Updates the key result and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name or a value outside the limits the API states throws
        /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such key result.
        public func update<Model>(
            with update: KeyResult.Update,
            _ shape: KeyResult.Shape<Model>
        ) async throws -> Model where Model.ID == KeyResult.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateKeyResultRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the key result and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: KeyResult.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == KeyResult.Field, Model.ID == KeyResult.ID {
            try await self.update(with: update, FieldShape<Model, KeyResult.Field>(model))
        }
    }
}
