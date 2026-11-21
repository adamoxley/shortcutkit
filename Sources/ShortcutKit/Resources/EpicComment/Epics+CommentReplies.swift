import Foundation

extension Epics.ByID.Comments {
    /// The replies to one comment, from ``Epics/ByID/Comments/ByID/replies``.
    ///
    /// The API allows one level of replies, so a reply has none of its own.
    public struct Replies: Sendable {
        let client: ShortcutClient
        let epic: Epic.ID
        let comment: Comment.ID

        /// One page of the replies, as ``EpicComment/Full`` values. Options are as in ``list(_:limit:order:)``.
        public func list(
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil
        ) async throws -> Page<EpicComment.Full> {
            try await list(.full, limit: limit, order: order)
        }

        /// One page of the replies, the first or a later one.
        ///
        /// A later page, asked for with ``list(after:_:)``, takes no options: the API rejects a cursor sent with any
        /// parameter but `fields`.
        public func list<Model>(
            _ shape: EpicComment.Shape<Model>,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil
        ) async throws -> Page<Model> where Model.ID == Comment.ID? {
            try await client.perform(try firstPage(shape, limit: limit, order: order))
        }

        /// One page of the replies, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil
        ) async throws -> Page<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            try await list(FieldShape<Model, EpicComment.Field>(model), limit: limit, order: order)
        }

        /// The page of ``EpicComment/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<EpicComment.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of replies that follows one.
        public func list<Model>(
            after cursor: String,
            _ shape: EpicComment.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Comment.ID? {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of replies that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            try await list(after: cursor, FieldShape<Model, EpicComment.Field>(model))
        }

        /// Every reply, as ``EpicComment/Full`` values. Options are as in ``all(_:limit:order:)``.
        public func all(
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil
        ) -> PageSequence<EpicComment.Full> {
            all(.full, limit: limit, order: order)
        }

        /// Every reply, fetched a page at a time as the sequence is read.
        public func all<Model>(
            _ shape: EpicComment.Shape<Model>,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil
        ) -> PageSequence<Model> where Model.ID == Comment.ID? {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every reply, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<EpicComment.OrderField>? = nil
        ) -> PageSequence<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
            all(FieldShape<Model, EpicComment.Field>(model), limit: limit, order: order)
        }

        private func firstPage<Model>(
            _ shape: EpicComment.Shape<Model>,
            limit: Int?,
            order: Order<EpicComment.OrderField>?
        ) throws -> PageRequest<Model> where Model.ID == Comment.ID? {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            return PageRequest(
                path: "/epics/\(epic.rawValue)/comments/\(comment.rawValue)/comments",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
