extension AgentSessions {
    /// Starts a session on a story or an epic. It needs the agent's own token, with the `write` scope, and a
    /// subscription to session events from ``subscribe()``.
    ///
    /// ```swift
    /// let session = try await agent.agentSessions.create(on: .story(storyID), idempotencyKey: AgentSession.IdempotencyKey())
    /// ```
    ///
    /// A session the agent starts has no opening prompt, and ``AgentSession/createdBy`` is the agent. Repeat a failed call
    /// with the same key and the same target, and the API returns the session it made the first time.
    ///
    /// - Parameters:
    ///   - target: The story or epic to work on.
    ///   - idempotencyKey: The key of this session. Keep it for a retry.
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the token is not the agent's own,
    ///   ``ShortcutError/validation(fields:response:)`` while session events are off, ``ShortcutError/notFound(_:)``
    ///   when the story or epic does not exist, and ``ShortcutError/conflict(_:)`` when the key was used for another
    ///   story or epic.
    public func create(
        on target: AgentSession.Target,
        idempotencyKey: AgentSession.IdempotencyKey
    ) async throws -> AgentSession {
        let body = CreateAgentSessionBody(target: target, idempotencyKey: idempotencyKey)

        return try await client.perform(CreateAgentSessionRequest(body: body))
    }
}
