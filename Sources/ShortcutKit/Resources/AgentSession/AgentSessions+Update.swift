extension AgentSessions.ByID {
    /// Replaces the session's plan, its links, or both. It needs the agent's own token, with the `write` scope.
    ///
    /// ```swift
    /// let updated = try await agent.agentSessions(id).update(with: .init(plan: .set(steps)), version: session.version)
    /// ```
    ///
    /// Only the fields set in `update` are sent. A non-empty update counts as the agent's activity, so it brings a
    /// ``AgentSession/Status/stale`` session back to ``AgentSession/Status/active``.
    ///
    /// - Parameters:
    ///   - update: The changes to make.
    ///   - version: The session's ``AgentSession/version`` as last read.
    /// - Returns: The session after the change.
    /// - Throws: ``ShortcutError/validation(fields:response:)`` before anything is sent when a field is outside what
    ///   the API accepts, ``ShortcutError/forbidden(_:)`` when the token is not the agent's own,
    ///   ``ShortcutError/notFound(_:)`` when there is no such session, and ``ShortcutError/conflict(_:)`` when the
    ///   session has changed since `version`, or is closed. Read the session again and retry with its version.
    public func update(with update: AgentSession.Update, version: Int) async throws -> AgentSession {
        let violations = update.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            UpdateAgentSessionRequest(id: id, body: .init(version: version, update: update)))
    }
}
