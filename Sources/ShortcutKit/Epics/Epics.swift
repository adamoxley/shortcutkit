import Foundation

extension ShortcutClient {
    /// Operations on epics.
    public var epics: Epics {
        Epics(client: self)
    }
}

/// Operations on epics, reached through ``ShortcutClient/epics``.
public struct Epics: Sendable {
    let client: ShortcutClient

    /// One page of epics, the first or a later one.
    ///
    /// A first page carries the options given. The API rejects a request that sends a cursor together with any other
    /// parameter, so a later page, asked for with ``list(after:)``, takes no options: its cursor already stands for
    /// the first page's limit, order and filter.
    ///
    /// - Parameters:
    ///   - limit: How many epics a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent. The API's default is 10.
    ///   - order: How the epics are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived epics are included. They are left out when `nil`.
    /// - Returns: The epics on the page, and the cursor for the next page if there is one.
    public func list(
        limit: Int? = nil,
        order: Epic.Order? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) async throws -> Page<Epic.Summary> {
        try await client.perform(Self.firstPage(limit: limit, order: order, archived: archived))
    }

    /// The page of epics that follows one.
    ///
    /// - Parameter cursor: The ``Page/nextCursor`` of the previous page.
    public func list(after cursor: String) async throws -> Page<Epic.Summary> {
        try await client.perform(Self.firstPage(limit: nil, order: nil, archived: nil).next(cursor: cursor))
    }

    /// Every epic, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by cursor,
    /// so they are never sent again. Stopping early fetches no more pages than were needed, an error on any page ends
    /// the sequence, and cancelling the task stops it fetching. It does not say whether what it produced is the
    /// complete list.
    ///
    /// - Parameters:
    ///   - limit: How many epics each page holds, from 1 to 100. A value outside that range makes the sequence throw
    ///     ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    ///   - order: How the epics are ordered. The API's default applies when `nil`.
    ///   - archived: Whether archived epics are included. They are left out when `nil`.
    public func all(
        limit: Int? = nil,
        order: Epic.Order? = nil,
        archived: Epic.ArchivedFilter? = nil
    ) -> PageSequence<Epic.Summary> {
        do {
            let request = try Self.firstPage(limit: limit, order: order, archived: archived)

            return PageSequence(request: request, client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    /// One epic, with its full detail.
    ///
    /// - Parameter id: The epic to get.
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
    public func get(_ id: Epic.ID) async throws -> Epic.Detail {
        try await client.perform(GetEpicRequest(id: id)).entity
    }

    /// One page of an epic's health updates, the first or a later one.
    ///
    /// - Parameters:
    ///   - epic: The epic whose updates to list.
    ///   - limit: How many updates a page holds. The API's default applies when `nil`.
    ///   - order: How the updates are ordered. The API's default applies when `nil`.
    /// - Returns: The updates on the page, and the cursor for the next page if there is one.
    public func healthUpdates(
        of epic: Epic.ID,
        limit: Int? = nil,
        order: Epic.Health.Order? = nil
    ) async throws -> Page<Epic.Health.Update> {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(URLQueryItem(name: "limit", value: String(limit)))
        }

        switch order {
        case .updatedAt(let direction):
            parameters += Self.ordering(by: "updated_at", direction)
        case .createdAt(let direction):
            parameters += Self.ordering(by: "created_at", direction)
        case nil:
            break
        }

        let request = PageRequest<Epic.Health.Update>(path: Self.healthPath(of: epic), parameters: parameters)

        return try await client.perform(request)
    }

    /// The page of an epic's health updates that follows one. The cursor already stands for the first page's limit
    /// and order, so a later page takes no options.
    ///
    /// - Parameters:
    ///   - epic: The epic whose updates to list.
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    public func healthUpdates(of epic: Epic.ID, after cursor: String) async throws -> Page<Epic.Health.Update> {
        try await client.perform(PageRequest<Epic.Health.Update>(path: Self.healthPath(of: epic)).next(cursor: cursor))
    }

    /// Adds a health update to an epic.
    ///
    /// - Parameters:
    ///   - epic: The epic to add it to.
    ///   - status: How the epic is doing.
    ///   - text: Text to go with the update, or `nil` for none.
    /// - Returns: The update that was made.
    public func addHealthUpdate(
        to epic: Epic.ID,
        status: Epic.Health.Status,
        text: String? = nil
    ) async throws -> Epic.Health.Update {
        try await client.perform(CreateEpicHealthRequest(epic: epic, body: .init(status: status, text: text))).entity
    }

    private static func ordering(by field: String, _ direction: SortDirection) -> [URLQueryItem] {
        [URLQueryItem(name: "order_by", value: field), URLQueryItem(name: "order_dir", value: direction.queryValue)]
    }

    private static func healthPath(of epic: Epic.ID) -> String {
        "/epics/\(epic.rawValue)/epic-healths"
    }

    /// The workspace's epic workflow, with its default state and its states.
    ///
    /// The workflow belongs to the workspace and not to any one epic.
    public func workflow() async throws -> Epic.Workflow.Summary {
        try await client.perform(GetEpicWorkflowRequest()).entity
    }

    /// One page of the epic workflow's states, the first or a later one.
    ///
    /// - Parameters:
    ///   - limit: How many states a page holds. The API's default applies when `nil`.
    ///   - order: How the states are ordered. The API's default applies when `nil`.
    /// - Returns: The states on the page, and the cursor for the next page if there is one.
    public func states(limit: Int? = nil, order: Epic.State.Order? = nil) async throws -> Page<Epic.State.Summary> {
        var parameters: [URLQueryItem] = []

        if let limit {
            parameters.append(URLQueryItem(name: "limit", value: String(limit)))
        }

        if case .position(let direction) = order {
            parameters += Self.ordering(by: "position", direction)
        }

        let request = PageRequest<Epic.State.Summary>(path: "/epic-workflow/states", parameters: parameters)

        return try await client.perform(request)
    }

    /// The page of the epic workflow's states that follows one. The cursor already stands for the first page's limit
    /// and order, so a later page takes no options.
    ///
    /// - Parameter cursor: The ``Page/nextCursor`` of the previous page.
    public func states(after cursor: String) async throws -> Page<Epic.State.Summary> {
        try await client.perform(PageRequest<Epic.State.Summary>(path: "/epic-workflow/states").next(cursor: cursor))
    }

    /// Updates an epic and returns it as it is afterwards.
    ///
    /// Only the fields set in `changes` are sent. A name, description or external id outside the limits the API
    /// states throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - id: The epic to update.
    ///   - changes: What to change. Every field you leave alone stays as it is.
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
    public func update(_ id: Epic.ID, with changes: Epic.Update) async throws -> Epic.Detail {
        let violations = changes.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(UpdateEpicRequest(id: id, update: changes)).entity
    }

    static func firstPage(
        limit: Int?,
        order: Epic.Order?,
        archived: Epic.ArchivedFilter?
    ) throws -> PageRequest<Epic.Summary> {
        var parameters: [URLQueryItem] = []

        if let limit {
            guard (1...100).contains(limit) else {
                throw ShortcutError.validation(
                    fields: [.init(name: "limit", reason: "must be between 1 and 100")],
                    response: nil
                )
            }

            parameters.append(URLQueryItem(name: "limit", value: String(limit)))
        }

        if case .updatedAt(let direction) = order {
            parameters.append(URLQueryItem(name: "order_by", value: "updated_at"))
            parameters.append(URLQueryItem(name: "order_dir", value: direction.queryValue))
        }

        if let archived {
            parameters.append(URLQueryItem(name: "filter", value: archived.queryValue))
        }

        return PageRequest(path: "/epics", parameters: parameters)
    }
}
