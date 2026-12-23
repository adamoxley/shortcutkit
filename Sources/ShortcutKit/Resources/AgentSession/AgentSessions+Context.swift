extension AgentSessions.ByID {
    /// The current text of the story or epic the session is on.
    ///
    /// The text is read again on every call, so it follows what people change in the story or epic.
    ///
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such session, or it is not visible to the token.
    public func context() async throws -> AgentSession.Context {
        try await client.perform(GetAgentSessionContextRequest(id: id))
    }
}
