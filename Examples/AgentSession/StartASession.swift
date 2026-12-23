import Foundation
import ShortcutKit

// An agent can start a session itself, with its own token. A session it starts has no opening prompt. The idempotency
// key makes the call safe to repeat: the same key and the same story return the session the first call made, so make
// the key once and keep it for a retry.

/// Starts a session on a story. The API refuses while the agent is not subscribed to session events, so the agent
/// subscribes and tries again with the same key.
func startASession(on story: Story.ID, as agent: ShortcutClient) async throws -> AgentSession {
    let key = AgentSession.IdempotencyKey()

    do {
        return try await agent.agentSessions.create(on: .story(story), idempotencyKey: key)
    } catch ShortcutError.validation {
        _ = try await agent.agentSessions.subscribe()

        return try await agent.agentSessions.create(on: .story(story), idempotencyKey: key)
    }
}
