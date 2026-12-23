extension AgentSessions {
    /// Subscribes the agent to session events. It needs the agent's own token, with the `write` scope.
    ///
    /// ```swift
    /// let agent = ShortcutClient(identity: Identity(token: accessToken, workspace: "acme"))
    /// let subscription = try await agent.agentSessions.subscribe()
    /// ```
    ///
    /// Sessions are off until the agent subscribes in each workspace it is active in. Once they are on, Shortcut
    /// starts a session when someone assigns the agent, mentions it or replies to its comment, and tells the agent's
    /// webhook URL about each new session and prompt. Sessions start only for interactions after this call, and Shortcut
    /// does not replay earlier ones. Calling it again while they are on changes nothing.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the token is not the agent's own,
    ///   ``ShortcutError/validation(fields:response:)`` when the agent has no webhook URL or no signing secret, and
    ///   ``ShortcutError/server(_:)`` when Shortcut cannot check whether the workspace can use sessions.
    public func subscribe() async throws -> AgentSession.Subscription {
        try await client.perform(SubscribeAgentSessionsRequest(body: SubscribeAgentSessionsBody(enabled: true)))
    }

    /// Unsubscribes the agent from session events. It needs the agent's own token, with the `write` scope.
    ///
    /// The agent receives the older mention and assignment webhooks again. Shortcut closes every one of the agent's
    /// sessions, finished ones included, with ``AgentSession/ClosedReason/installationUnavailable``. A finished session
    /// keeps its status and history, and a person who prompts one of them is refused.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the token is not the agent's own.
    public func unsubscribe() async throws -> AgentSession.Subscription {
        try await client.perform(SubscribeAgentSessionsRequest(body: SubscribeAgentSessionsBody(enabled: false)))
    }
}
