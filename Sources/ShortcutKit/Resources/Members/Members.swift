import Foundation

extension ShortcutClient {
    /// Operations on members.
    public var members: Members {
        Members(client: self)
    }
}

/// Operations on members, reached through ``ShortcutClient/members``.
///
/// Every operation takes the ``Fields`` it should return: `.basic` by default, a preset such as `.summary`, a few fields
/// as an array, or `.all` to leave the choice to the API. A property of the result that was not asked for reads as
/// `nil`.
public struct Members: Sendable {
    let client: ShortcutClient

    /// One page of the workspace's members, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``list(after:fields:)``, takes no options: its cursor
    /// already stands for the first page's limit, order and filter.
    ///
    /// - Parameters:
    ///   - fields: Which fields of each member to return.
    ///   - limit: How many members a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the members are ordered. The API's default applies when `nil`.
    ///   - disabled: Whether disabled members are included. They are left out when `nil`.
    /// - Returns: The members on the page, and the cursor for the next page if there is one.
    public func list(
        fields: Fields<Member.Field> = .basic,
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) async throws -> Page<Member.Entity> {
        try await client.perform(Self.firstPage(fields: fields, limit: limit, order: order, disabled: disabled))
    }

    /// The page of members that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - fields: Which fields of each member to return. Use the selection the first page used.
    public func list(after cursor: String, fields: Fields<Member.Field> = .basic) async throws -> Page<Member.Entity> {
        let first = try Self.firstPage(fields: fields, limit: nil, order: nil, disabled: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Every member, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
    /// so they are never sent again, apart from `fields`. Stopping early fetches no more pages than were needed, an
    /// error on any page ends the sequence, and cancelling the task stops it fetching. It does not say whether what it
    /// produced is the complete list.
    ///
    /// - Parameters:
    ///   - fields: Which fields of each member to return.
    ///   - limit: How many members each page holds, from 1 to 100. A value outside that range makes the sequence throw
    ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    ///   - order: How the members are ordered. The API's default applies when `nil`.
    ///   - disabled: Whether disabled members are included. They are left out when `nil`.
    public func all(
        fields: Fields<Member.Field> = .basic,
        limit: Int? = nil,
        order: Order<Member.OrderField>? = nil,
        disabled: Member.DisabledFilter? = nil
    ) -> PageSequence<Member.Entity> {
        do {
            let request = try Self.firstPage(fields: fields, limit: limit, order: order, disabled: disabled)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// One member.
    ///
    /// - Parameters:
    ///   - id: The member to get.
    ///   - fields: Which fields of the member to return.
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such member.
    public func get(_ id: Member.ID, fields: Fields<Member.Field> = .basic) async throws -> Member.Entity {
        try await client.perform(GetMemberRequest(id: id, fields: fields)).entity
    }

    static func firstPage(
        fields: Fields<Member.Field>,
        limit: Int?,
        order: Order<Member.OrderField>?,
        disabled: Member.DisabledFilter?
    ) throws -> PageRequest<Member.Entity> {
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

        return PageRequest(path: "/members", parameters: parameters, fields: fields.queryItem)
    }
}
