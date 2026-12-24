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

        // MARK: - Post

        /// Posts one step of the agent's work to the session. It needs the agent's own token, with the `write` scope.
        ///
        /// ```swift
        /// let key = AgentSession.IdempotencyKey()
        /// let posted = try await agent.agentSessions(id).activities.post(
        ///     try .response("I split this Story into SC-124 and SC-125."), turn: session.turn, idempotencyKey: key)
        /// ```
        ///
        /// A thought or an action makes the session ``AgentSession/Status/active``, a question
        /// ``AgentSession/Status/awaitingInput``, a response ``AgentSession/Status/complete`` and an error
        /// ``AgentSession/Status/error``. After a response or an error the turn is over, and the API refuses more
        /// activities until a person prompts the session again. Repeat a failed call with the same key.
        ///
        /// - Parameters:
        ///   - draft: What to post.
        ///   - turn: The session's current ``AgentSession/turn``, which an event for the session carries.
        ///   - idempotencyKey: The key of this activity. Keep it for a retry.
        /// - Returns: The stored activity.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` before anything is sent when `turn` is not positive,
        ///   ``ShortcutError/forbidden(_:)`` when the token is not the agent's own, ``ShortcutError/notFound(_:)`` when
        ///   there is no such session, and ``ShortcutError/conflict(_:)`` when the session is closed, the turn is not the
        ///   current one or is over, a stop was requested and the draft is not a response or an error, or the key was
        ///   used with a different activity.
        public func post(
            _ draft: AgentActivity.Draft,
            turn: Int,
            idempotencyKey: AgentSession.IdempotencyKey
        ) async throws -> AgentActivity {
            if let violation = AgentSession.violation(ofTurn: turn) {
                throw ShortcutError.validation(fields: [violation], response: nil)
            }

            let body = CreateAgentActivityBody(idempotencyKey: idempotencyKey, turn: turn, draft: draft)

            return try await client.perform(CreateAgentActivityRequest(session: session, body: body))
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
