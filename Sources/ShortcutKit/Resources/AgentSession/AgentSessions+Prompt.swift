import Foundation

extension AgentSessions.ByID {
    /// Sends a person's message to the session. It is for people: an agent's token is refused with
    /// ``ShortcutError/forbidden(_:)``.
    ///
    /// ```swift
    /// let key = AgentSession.IdempotencyKey()
    /// let sent = try await client.agentSessions(id).prompt(
    ///     try .message("Also add a Story for the CSV export."), turn: session.turn, idempotencyKey: key)
    /// ```
    ///
    /// A message and an answer start the turn after `turn`. A stop is stored on `turn` and starts nothing. Repeat a
    /// failed call with the same key, so the API stores the prompt once.
    ///
    /// - Parameters:
    ///   - prompt: What to send.
    ///   - turn: The session's current ``AgentSession/turn``. Read the session again when a conflict says it moved.
    ///   - idempotencyKey: The key of this prompt. Keep it for a retry.
    /// - Returns: The stored prompt.
    /// - Throws: ``ShortcutError/validation(fields:response:)`` before anything is sent when `turn` is not positive,
    ///   ``ShortcutError/notFound(_:)`` when there is no such session, and ``ShortcutError/conflict(_:)`` when the turn
    ///   is not the current one, the question is not open to an answer, a stop is sent to a session that has finished, or
    ///   the key was used with a different prompt.
    public func prompt(
        _ prompt: AgentSession.Prompt,
        turn: Int,
        idempotencyKey: AgentSession.IdempotencyKey
    ) async throws -> AgentActivity {
        if let violation = AgentSession.violation(ofTurn: turn) {
            throw ShortcutError.validation(fields: [violation], response: nil)
        }

        let body = PromptAgentSessionBody(idempotencyKey: idempotencyKey, turn: turn, prompt: prompt)

        return try await client.perform(PromptAgentSessionRequest(id: id, body: body))
    }
}
