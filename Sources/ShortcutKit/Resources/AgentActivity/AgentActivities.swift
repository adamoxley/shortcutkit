import Foundation

extension AgentSessions.ByID {
    /// The activities of the session.
    public var activities: AgentSessions.Activities {
        AgentSessions.Activities(client: client, session: id)
    }
}

extension AgentSessions {
    /// The activities of one session, reached through ``AgentSessions/ByID/activities``.
    ///
    /// ```swift
    /// for try await activity in client.agentSessions(id).activities.all() {
    ///     print(activity.content)
    /// }
    /// ```
    ///
    /// A person's token and an agent's token both read activities. They come oldest first, and the API takes no
    /// `fields` here.
    public struct Activities: Sendable {
        let client: ShortcutClient
        let session: AgentSession.ID

        // MARK: - List

        /// One page of the session's activities, from the first.
        ///
        /// - Parameter limit: How many activities a page holds, from 1 to 100. A value outside that range throws
        ///   ``ShortcutError/validation(fields:response:)`` before anything is sent.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such session, or it is not visible to the token.
        public func list(limit: Int? = nil) async throws -> Page<AgentActivity> {
            try await client.perform(try firstPage(limit: limit))
        }

        /// The page of activities that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - limit: The limit the previous page used.
        public func list(after cursor: String, limit: Int? = nil) async throws -> Page<AgentActivity> {
            try await client.perform(try firstPage(limit: limit).next(cursor: cursor))
        }

        /// The activities that come after one already read, for example to look for what an agent posted since.
        ///
        /// - Parameters:
        ///   - sequence: The ``AgentActivity/sequence`` of the last activity read.
        ///   - limit: How many activities a page holds, from 1 to 100.
        public func list(after sequence: Int, limit: Int? = nil) async throws -> Page<AgentActivity> {
            try await list(after: String(sequence), limit: limit)
        }

        // MARK: - All

        /// Every activity of the session, oldest first, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. A limit outside 1 to 100 makes the sequence throw
        /// ``ShortcutError/validation(fields:response:)`` when it is first read, before anything is sent.
        public func all(limit: Int? = nil) -> PageSequence<AgentActivity> {
            do {
                return PageSequence(request: try firstPage(limit: limit), client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        private func firstPage(limit: Int?) throws -> PageRequest<AgentActivity> {
            var carried: [URLQueryItem] = []

            if let limit {
                carried.append(try Limit(limit).queryItem)
            }

            return PageRequest(
                path: "/agent-sessions/\(session.rawValue.uuidString.lowercased())/activities",
                fields: nil,
                carrying: carried,
                cursorName: "after"
            )
        }
    }
}
