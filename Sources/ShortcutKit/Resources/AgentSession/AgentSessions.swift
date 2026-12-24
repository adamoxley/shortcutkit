import Foundation

extension ShortcutClient {
    /// Operations on agent sessions.
    public var agentSessions: AgentSessions {
        AgentSessions(client: self)
    }
}

/// Operations on agent sessions, reached through ``ShortcutClient/agentSessions``.
///
/// The sessions on a story or an epic are listed on `client.agentSessions`. An operation on one session is called on
/// `client.agentSessions(id)`.
///
/// A person's token and an agent's token both read sessions. A person sees the sessions visible to them, and an
/// agent sees only its own.
public struct AgentSessions: Sendable {
    let client: ShortcutClient

    /// The operations on one session.
    ///
    /// ```swift
    /// let session = try await client.agentSessions(id).get()
    /// ```
    ///
    /// - Parameter id: The session. Take it from a list.
    public func callAsFunction(_ id: AgentSession.ID) -> ByID {
        ByID(client: client, id: id)
    }

    // MARK: - List

    /// One page of the sessions on a story or an epic, newest first.
    ///
    /// ```swift
    /// let page = try await client.agentSessions.list(on: .story(storyID), limit: 20)
    /// ```
    ///
    /// - Parameters:
    ///   - target: The story or epic whose sessions to list.
    ///   - limit: How many sessions a page holds, from 1 to 100. A value outside that range throws
    ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
    /// - Throws: ``ShortcutError/notFound(_:)`` when the story or epic does not exist.
    public func list(on target: AgentSession.Target, limit: Int? = nil) async throws -> Page<AgentSession> {
        try await client.perform(try Self.firstPage(on: target, limit: limit))
    }

    /// The page of sessions that follows one.
    ///
    /// - Parameters:
    ///   - target: The story or epic the previous page listed.
    ///   - cursor: The ``Page/nextCursor`` of the previous page.
    ///   - limit: The limit the previous page used.
    public func list(
        on target: AgentSession.Target,
        after cursor: String,
        limit: Int? = nil
    ) async throws -> Page<AgentSession> {
        let first = try Self.firstPage(on: target, limit: limit)

        return try await client.perform(first.next(cursor: cursor))
    }

    // MARK: - All

    /// Every session on a story or an epic, newest first, fetched a page at a time as the sequence is read.
    ///
    /// Iterate it with `for try await`. A limit outside 1 to 100 makes the sequence throw
    /// ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
    public func all(on target: AgentSession.Target, limit: Int? = nil) -> PageSequence<AgentSession> {
        do {
            return PageSequence(request: try Self.firstPage(on: target, limit: limit), client: client)
        } catch {
            return PageSequence { _ in throw error }
        }
    }

    private static func firstPage(
        on target: AgentSession.Target,
        limit: Int?
    ) throws -> PageRequest<AgentSession> {
        var carried = target.queryItems

        if let limit {
            carried.append(try Limit(limit).queryItem)
        }

        return PageRequest(path: "/agent-sessions", fields: nil, carrying: carried)
    }
}

extension AgentSessions {
    /// The operations on one session, from ``AgentSessions/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: AgentSession.ID

        /// The session.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such session, or it is not visible to the token.
        public func get() async throws -> AgentSession {
            try await client.perform(GetAgentSessionRequest(id: id))
        }
    }
}
