import Foundation

extension ShortcutClient {
    /// Operations on members.
    public var members: Members {
        Members(client: self)
    }
}

/// Operations on members, reached through ``ShortcutClient/members``.
///
/// The collection operations (`list`, `all`) are called on `client.members`. An operation on one member is called on
/// `client.members(id)`.
///
/// Every operation returns a ``Member/Full``, as the API does. Pass the type of a model of your own to
/// ask for fewer fields. The shape also decides which `fields` the request sends.
public struct Members: Sendable {
    let client: ShortcutClient

    // MARK: - One member

    /// The operations on one member.
    ///
    /// ```swift
    /// let member = try await client.members(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The member. Take it from a list or from a value that holds it, such as an epic's owner.
    public func callAsFunction(_ id: Member.ID) -> ByID {
        ByID(client: client, id: id)
    }

    // MARK: - List

    /// One page of the workspace's members, as ``Member/Full`` values. Options are as in
    /// ``list(_:limit:order:disabled:)``.
    public func list(
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) async throws -> Page<Member.Full> {
        try await list(.full, limit: limit, order: order, disabled: disabled)
    }

    /// One page of the workspace's members, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options: its cursor already
    /// stands for the first page's limit, order and filter.
    ///
    /// - Parameters:
    ///   - shape: What to return for each member.
    ///   - limit: How many members a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the members are ordered. The API's default applies when `nil`.
    ///   - disabled: Whether disabled members are included. They are left out when `nil`.
    /// - Returns: The members on the page, and the cursor for the next page if there is one.
    public func list<Model>(
        _ shape: Member.Shape<Model>,
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Member.ID {
        try await client.perform(
            Self.firstPage(shape, limit: limit, order: order, disabled: disabled))
    }

    /// One page of members, as a model that declares its own fields. Options are as in
    /// ``list(_:limit:order:disabled:)``.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Member.Field, Model.ID == Member.ID {
        try await list(FieldShape<Model, Member.Field>(model), limit: limit, order: order, disabled: disabled)
    }

    /// The page of ``Member/Full`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Member.Full> {
        try await list(after: cursor, .full)
    }

    /// The page of members that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - shape: What to return for each member. Use the shape the first page used.
    public func list<Model>(after cursor: String, _ shape: Member.Shape<Model>) async throws -> Page<Model>
    where Model.ID == Member.ID {
        let first: PageRequest<Model> = try Self.firstPage(shape, limit: nil, order: nil, disabled: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// The page of members that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(after cursor: String, _ model: Model.Type) async throws -> Page<Model>
    where Model.Field == Member.Field, Model.ID == Member.ID {
        try await list(after: cursor, FieldShape<Model, Member.Field>(model))
    }

    // MARK: - All

    /// Every member, as ``Member/Full`` values. Options are as in ``all(_:limit:order:disabled:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) -> PageSequence<Member.Full> {
        all(.full, limit: limit, order: order, disabled: disabled)
    }

    /// Every member, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
    /// so they are never sent again, apart from `fields`. Stopping early fetches no more pages than were needed, an
    /// error on any page ends the sequence, and cancelling the task stops it fetching. It does not say whether what it
    /// produced is the complete list.
    ///
    /// - Parameters:
    ///   - shape: What to return for each member.
    ///   - limit: How many members each page holds, from 1 to 100. A value outside that range makes the sequence throw
    ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    ///   - order: How the members are ordered. The API's default applies when `nil`.
    ///   - disabled: Whether disabled members are included. They are left out when `nil`.
    public func all<Model>(
        _ shape: Member.Shape<Model>,
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Member.ID {
        do {
            let request: PageRequest<Model> = try Self.firstPage(
                shape, limit: limit, order: order, disabled: disabled)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// Every member, as a model that declares its own fields. Options are as in ``all(_:limit:order:disabled:)``.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Member.Field, Model.ID == Member.ID {
        all(FieldShape<Model, Member.Field>(model), limit: limit, order: order, disabled: disabled)
    }

    static func firstPage<Model>(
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

        return PageRequest(path: "/members", parameters: parameters, fields: shape.fields.queryItem)
    }
}

extension Members {
    /// The operations on one member, from ``Members/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Member.ID

        /// The member, as a ``Member/Full``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such member.
        public func get() async throws -> Member.Full {
            try await get(.full)
        }

        /// The member.
        ///
        /// - Parameter shape: What to return.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such member, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Member.Shape<Model>) async throws -> Model where Model.ID == Member.ID {
            try await client.perform(GetMemberRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The member, as a model that declares its own fields.
        ///
        /// ```swift
        /// let member = try await client.members(id).get(MyMember.self)
        /// ```
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Member.Field, Model.ID == Member.ID {
            try await get(FieldShape<Model, Member.Field>(model))
        }

        /// Updates the member and returns them as a ``Member/Full`` afterwards. See ``update(with:_:)``.
        public func update(with update: Member.Update) async throws -> Member.Full {
            try await self.update(with: update, .full)
        }

        /// Updates the member and returns them as they are afterwards.
        ///
        /// Only the fields set in `update` are sent. A role the API doesn't accept throws
        /// ``ShortcutError/validation(fields:response:)`` before anything is sent. The API needs an admin for this, and
        /// answers 403 to anyone else.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such member.
        public func update<Model>(
            with update: Member.Update,
            _ shape: Member.Shape<Model>
        ) async throws -> Model where Model.ID == Member.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateMemberRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the member and returns them as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Member.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Member.Field, Model.ID == Member.ID {
            try await self.update(with: update, FieldShape<Model, Member.Field>(model))
        }
    }
}
