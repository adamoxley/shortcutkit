import Foundation

extension ShortcutClient {
    /// Operations on epics.
    public var epics: Epics {
        Epics(client: self)
    }
}

/// Operations on epics, reached through ``ShortcutClient/epics``.
///
/// Every operation takes the ``Fields`` it should return. The API sends every field when it is not told which, so each
/// call asks for exactly what it names: `.basic` by default, a preset such as `.summary` or `.detail`, a few fields as
/// an array, or `.all` to leave the choice to the API. A property of the result that was not asked for reads as `nil`.
public struct Epics: Sendable {
    let client: ShortcutClient

    /// One page of epics, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter but `fields`, so a later page, asked for with ``list(after:fields:)``, takes no options: its cursor
    /// already stands for the first page's limit, order and filter.
    ///
    /// - Parameters:
    ///   - fields: Which fields of each epic to return.
    ///   - limit: How many epics a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the epics are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived epics are included. They are left out when `nil`.
    /// - Returns: The epics on the page, and the cursor for the next page if there is one.
    public func list(
        fields: Fields<Epic.Field> = .basic,
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Epic.Entity> {
        try await client.perform(Self.firstPage(fields: fields, limit: limit, order: order, archived: archived))
    }

    /// The page of epics that follows one.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - fields: Which fields of each epic to return. Use the selection the first page used.
    public func list(after cursor: String, fields: Fields<Epic.Field> = .basic) async throws -> Page<Epic.Entity> {
        let first = try Self.firstPage(fields: fields, limit: nil, order: nil, archived: nil)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Every epic, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
    /// so they are never sent again, apart from `fields`. Stopping early fetches no more pages than were needed, an
    /// error on any page ends the sequence, and cancelling the task stops it fetching. It does not say whether what it
    /// produced is the complete list.
    ///
    /// - Parameters:
    ///   - fields: Which fields of each epic to return.
    ///   - limit: How many epics each page holds, from 1 to 100. A value outside that range makes the sequence throw
    ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    ///   - order: How the epics are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived epics are included. They are left out when `nil`.
    public func all(
        fields: Fields<Epic.Field> = .basic,
        limit: Int? = nil,
        order: Order<Epic.OrderField>? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) -> PageSequence<Epic.Entity> {
        do {
            let request = try Self.firstPage(fields: fields, limit: limit, order: order, archived: archived)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// One epic.
    ///
    /// - Parameters:
    ///   - id: The epic to get.
    ///   - fields: Which fields of the epic to return.
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
    public func get(_ id: Epic.ID, fields: Fields<Epic.Field> = .basic) async throws -> Epic.Entity {
        try await client.perform(GetEpicRequest(id: id, fields: fields)).entity
    }

    /// One page of an epic's health updates, the first or a later one.
    ///
    /// - Parameters:
    ///   - epic: The epic whose updates to list.
    ///   - fields: Which fields of each update to return.
    ///   - limit: How many updates a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default applies when `nil`.
    ///   - order: How the updates are ordered. The API's default applies when `nil`.
    /// - Returns: The updates on the page, and the cursor for the next page if there is one.
    public func healthUpdates(
        of epic: Epic.ID,
        fields: Fields<Epic.Health.Field> = .basic,
        limit: Int? = nil,
        order: Order<Epic.Health.OrderField>? = nil
    ) async throws -> Page<Epic.Health.Update> {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        if let order {
            parameters += order.queryItems
        }

        let request = PageRequest<Epic.Health.Update>(
            path: Self.healthPath(of: epic),
            parameters: parameters,
            fields: fields.queryItem
        )

        return try await client.perform(request)
    }

    /// The page of an epic's health updates that follows one. The cursor already stands for the first page's limit
    /// and order, so a later page takes no options.
    ///
    /// - Parameters:
    ///   - epic: The epic whose updates to list.
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - fields: Which fields of each update to return. Use the selection the first page used.
    public func healthUpdates(
        of epic: Epic.ID,
        after cursor: String,
        fields: Fields<Epic.Health.Field> = .basic
    ) async throws -> Page<Epic.Health.Update> {
        let first = PageRequest<Epic.Health.Update>(path: Self.healthPath(of: epic), fields: fields.queryItem)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Adds a health update to an epic.
    ///
    /// - Parameters:
    ///   - epic: The epic to add it to.
    ///   - status: How the epic is doing.
    ///   - text: Text to go with the update, or `nil` for none.
    ///   - fields: Which fields of the new update to return.
    /// - Returns: The update that was made.
    public func addHealthUpdate(
        to epic: Epic.ID,
        status: Epic.Health.Status,
        text: String? = nil,
        fields: Fields<Epic.Health.Field> = .basic
    ) async throws -> Epic.Health.Update {
        let request = CreateEpicHealthRequest(
            epic: epic,
            body: .init(status: status, text: text),
            fields: fields
        )

        return try await client.perform(request).entity
    }

    private static func healthPath(of epic: Epic.ID) -> String {
        "/epics/\(epic.rawValue)/epic-healths"
    }

    /// The workspace's epic workflow, with its default state and its states.
    ///
    /// The workflow belongs to the workspace and not to any one epic.
    ///
    /// - Parameter fields: Which fields of the workflow to return.
    public func workflow(fields: Fields<Epic.Workflow.Field> = .basic) async throws -> Epic.Workflow.Entity {
        try await client.perform(GetEpicWorkflowRequest(fields: fields)).entity
    }

    /// One page of the epic workflow's states, the first or a later one.
    ///
    /// - Parameters:
    ///   - fields: Which fields of each state to return.
    ///   - limit: How many states a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default applies when `nil`.
    ///   - order: How the states are ordered. The API's default applies when `nil`.
    /// - Returns: The states on the page, and the cursor for the next page if there is one.
    public func states(
        fields: Fields<Epic.State.Field> = .basic,
        limit: Int? = nil,
        order: Order<Epic.State.OrderField>? = nil
    ) async throws -> Page<Epic.State.Entity> {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(try Limit(limit).queryItem)
        }

        if let order {
            parameters += order.queryItems
        }

        let request = PageRequest<Epic.State.Entity>(
            path: "/epic-workflow/states",
            parameters: parameters,
            fields: fields.queryItem
        )

        return try await client.perform(request)
    }

    /// The page of the epic workflow's states that follows one. The cursor already stands for the first page's limit
    /// and order, so a later page takes no options.
    ///
    /// - Parameters:
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - fields: Which fields of each state to return. Use the selection the first page used.
    public func states(
        after cursor: String,
        fields: Fields<Epic.State.Field> = .basic
    ) async throws -> Page<Epic.State.Entity> {
        let first = PageRequest<Epic.State.Entity>(path: "/epic-workflow/states", fields: fields.queryItem)

        return try await client.perform(first.next(cursor: cursor))
    }

    /// Updates an epic and returns it as it is afterwards.
    ///
    /// Only the fields set in `update` are sent. A name, description or external id outside the limits the API
    /// states throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - id: The epic to update.
    ///   - update: What to change. Every field you leave alone stays as it is.
    ///   - fields: Which fields of the updated epic to return.
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
    public func update(
        _ id: Epic.ID,
        with update: Epic.Update,
        fields: Fields<Epic.Field> = .basic
    ) async throws -> Epic.Entity {
        let violations = update.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(UpdateEpicRequest(id: id, update: update, fields: fields)).entity
    }

    static func firstPage(
        fields: Fields<Epic.Field>,
        limit: Int?,
        order: Order<Epic.OrderField>?,
        archived: Epic.ArchivedFilter?
    ) throws -> PageRequest<Epic.Entity> {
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

        return PageRequest(path: "/epics", parameters: parameters, fields: fields.queryItem)
    }
}
