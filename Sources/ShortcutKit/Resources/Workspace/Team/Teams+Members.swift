import Foundation

extension Teams.ByID {
    /// The members of the team.
    ///
    /// ```swift
    /// for try await member in client.teams(id).members.all() {
    ///     print(member.name)
    /// }
    /// ```
    ///
    /// The team's own `members` field, on ``Team/Full``, holds the first few only.
    public var members: TeamMembers {
        TeamMembers(client: client, team: self.id)
    }

    /// The operations on the members in one team, from ``Teams/ByID/members``.
    ///
    /// Every operation takes a ``Member/Shape`` that says what comes back. With none, it is ``Member/Slim``. Pass `.full`
    /// for ``Member/Full``, or the type of a model of your own.
    public struct TeamMembers: Sendable {
        let client: ShortcutClient
        let team: Team.ID

        // MARK: - List

        /// One page of the team's members, as ``Member/Slim`` values. Options are as in
        /// ``list(_:limit:order:disabled:)``.
        public func list(
            limit: Int? = nil,
            order: Order<Member.OrderField>? = nil,
            disabled: Member.DisabledFilter? = nil
        ) async throws -> Page<Member.Slim> {
            try await list(.slim, limit: limit, order: order, disabled: disabled)
        }

        /// One page of the team's members, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each member, such as `.full`.
        ///   - limit: How many members a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the members are ordered. The API's default applies when `nil`.
        ///   - disabled: Whether disabled members are included. They are left out when `nil`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such team.
        public func list<Model>(
            _ shape: Member.Shape<Model>,
            limit: Int? = nil,
            order: Order<Member.OrderField>? = nil,
            disabled: Member.DisabledFilter? = nil
        ) async throws -> Page<Model> where Model.ID == Member.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, disabled: disabled))
        }

        /// One page of the team's members, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Member.OrderField>? = nil,
            disabled: Member.DisabledFilter? = nil
        ) async throws -> Page<Model> where Model.Field == Member.Field, Model.ID == Member.ID {
            try await list(FieldShape<Model, Member.Field>(model), limit: limit, order: order, disabled: disabled)
        }

        /// The page of ``Member/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<Member.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of members that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each member. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: Member.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == Member.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, disabled: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of members that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == Member.Field, Model.ID == Member.ID {
            try await list(after: cursor, FieldShape<Model, Member.Field>(model))
        }

        // MARK: - All

        /// Every member in the team, as ``Member/Slim`` values. Options are as in ``all(_:limit:order:disabled:)``.
        public func all(
            limit: Int? = nil,
            order: Order<Member.OrderField>? = nil,
            disabled: Member.DisabledFilter? = nil
        ) -> PageSequence<Member.Slim> {
            all(.slim, limit: limit, order: order, disabled: disabled)
        }

        /// Every member in the team, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: Member.Shape<Model>,
            limit: Int? = nil,
            order: Order<Member.OrderField>? = nil,
            disabled: Member.DisabledFilter? = nil
        ) -> PageSequence<Model> where Model.ID == Member.ID {
            do {
                let request: PageRequest<Model> = try firstPage(
                    shape, limit: limit, order: order, disabled: disabled)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every member in the team, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<Member.OrderField>? = nil,
            disabled: Member.DisabledFilter? = nil
        ) -> PageSequence<Model> where Model.Field == Member.Field, Model.ID == Member.ID {
            all(FieldShape<Model, Member.Field>(model), limit: limit, order: order, disabled: disabled)
        }

        private func firstPage<Model>(
            _ shape: Member.Shape<Model>,
            limit: Int?,
            order: Order<Member.OrderField>?,
            disabled: Member.DisabledFilter?
        ) throws -> PageRequest<Model> where Model.ID == Member.ID {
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

            return PageRequest(
                path: "/teams/\(team.rawValue.uuidString.lowercased())/members",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
