import Foundation

extension Admin {
    /// Operations on the workspace's API tokens, reached through ``Admin/tokens``.
    ///
    /// The lists are called on `client.admin.tokens`, and deleting one token on `client.admin.tokens(id)`. They need a
    /// token with the `admin` scope, and without it the API answers with ``ShortcutError/forbidden(_:)``.
    ///
    /// Every list returns a ``WorkspaceToken/Full``, as the API does. Pass the type of a model of your own to ask for
    /// fewer fields.
    public struct Tokens: Sendable {
        let client: ShortcutClient

        /// The operations on one token.
        ///
        /// - Parameter id: The token. Take it from a list.
        public func callAsFunction(_ id: WorkspaceToken.ID) -> ByID {
            ByID(client: client, id: id)
        }

        // MARK: - List

        /// One page of the workspace's tokens, as ``WorkspaceToken/Full`` values. Options are as in
        /// ``list(_:limit:order:disabled:)``.
        public func list(
            limit: Int? = nil,
            order: Order<WorkspaceToken.OrderField>? = nil,
            disabled: WorkspaceToken.DisabledFilter? = nil
        ) async throws -> Page<WorkspaceToken.Full> {
            try await list(.full, limit: limit, order: order, disabled: disabled)
        }

        /// One page of the workspace's tokens, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each token.
        ///   - limit: How many tokens a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the tokens are ordered. The API's default applies when `nil`.
        ///   - disabled: Whether disabled tokens are included. The API's default applies when `nil`.
        public func list<Model>(
            _ shape: WorkspaceToken.Shape<Model>,
            limit: Int? = nil,
            order: Order<WorkspaceToken.OrderField>? = nil,
            disabled: WorkspaceToken.DisabledFilter? = nil
        ) async throws -> Page<Model> where Model.ID == WorkspaceToken.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, disabled: disabled))
        }

        /// One page of the workspace's tokens, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<WorkspaceToken.OrderField>? = nil,
            disabled: WorkspaceToken.DisabledFilter? = nil
        ) async throws -> Page<Model> where Model.Field == WorkspaceToken.Field, Model.ID == WorkspaceToken.ID {
            try await list(
                FieldShape<Model, WorkspaceToken.Field>(model), limit: limit, order: order, disabled: disabled)
        }

        /// The page of ``WorkspaceToken/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<WorkspaceToken.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of tokens that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each token. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: WorkspaceToken.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == WorkspaceToken.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, disabled: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of tokens that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == WorkspaceToken.Field, Model.ID == WorkspaceToken.ID {
            try await list(after: cursor, FieldShape<Model, WorkspaceToken.Field>(model))
        }

        // MARK: - All

        /// Every token in the workspace, as ``WorkspaceToken/Full`` values. Options are as in
        /// ``all(_:limit:order:disabled:)``.
        public func all(
            limit: Int? = nil,
            order: Order<WorkspaceToken.OrderField>? = nil,
            disabled: WorkspaceToken.DisabledFilter? = nil
        ) -> PageSequence<WorkspaceToken.Full> {
            all(.full, limit: limit, order: order, disabled: disabled)
        }

        /// Every token in the workspace, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: WorkspaceToken.Shape<Model>,
            limit: Int? = nil,
            order: Order<WorkspaceToken.OrderField>? = nil,
            disabled: WorkspaceToken.DisabledFilter? = nil
        ) -> PageSequence<Model> where Model.ID == WorkspaceToken.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, disabled: disabled)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every token in the workspace, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<WorkspaceToken.OrderField>? = nil,
            disabled: WorkspaceToken.DisabledFilter? = nil
        ) -> PageSequence<Model> where Model.Field == WorkspaceToken.Field, Model.ID == WorkspaceToken.ID {
            all(FieldShape<Model, WorkspaceToken.Field>(model), limit: limit, order: order, disabled: disabled)
        }

        private func firstPage<Model>(
            _ shape: WorkspaceToken.Shape<Model>,
            limit: Int?,
            order: Order<WorkspaceToken.OrderField>?,
            disabled: WorkspaceToken.DisabledFilter?
        ) throws -> PageRequest<Model> where Model.ID == WorkspaceToken.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let disabled {
                parameters.append(disabled.queryItem)
            }

            return PageRequest(path: "/admin/tokens", parameters: parameters, fields: shape.fields.queryItem)
        }
    }
}

extension Admin.Tokens {
    /// The operations on one token, from ``Admin/Tokens/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: WorkspaceToken.ID

        /// Deletes the token, which stops working at once. Deleting the token the client is using locks the client
        /// out, so every request after it throws ``ShortcutError/unauthorized(identity:response:)``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such token.
        public func delete() async throws {
            try await client.perform(DeleteWorkspaceTokenRequest(id: id))
        }
    }
}
