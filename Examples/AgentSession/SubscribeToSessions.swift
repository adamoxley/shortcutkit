import Foundation
import ShortcutKit

// An agent calls the API with the OAuth access token it receives when a workspace admin activates it, and sends it the
// same way as any token. The token acts as the agent's own member in one workspace, and writes to sessions need its
// `write` scope. An access token lasts 30 minutes, so an agent makes a new identity and a new client each time it
// refreshes its token. The SDK does not run the OAuth flow, which belongs to the agent's own server.

/// Subscribes an agent to session events, so Shortcut starts a session whenever someone assigns the agent, mentions it
/// or replies to its comment. The agent needs a webhook URL and a signing secret first, or the API answers with a
/// validation error.
func subscribeToSessions(accessToken: String, workspace: String) async throws -> AgentSession.Subscription {
    let agent = ShortcutClient(identity: Identity(token: accessToken, workspace: workspace))

    return try await agent.agentSessions.subscribe()
}

/// Unsubscribes the agent. Shortcut closes every session of the agent, and the agent gets the older mention and
/// assignment webhooks again.
func unsubscribeFromSessions(with agent: ShortcutClient) async throws -> AgentSession.Subscription {
    try await agent.agentSessions.unsubscribe()
}
