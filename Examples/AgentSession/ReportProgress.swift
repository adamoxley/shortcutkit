import Foundation
import ShortcutKit

// An agent shows its plan and its links on the session. Each update replaces the whole list and names the session's
// version, so a session someone else changed since is refused with a conflict and the update is made again from the
// session as it is now. Changing a session needs the agent's own token.

/// Shows the agent's plan on a session, and reads the session again once when it changed in the meantime.
func showThePlan(
    _ steps: [AgentSession.Update.PlanItem],
    on session: AgentSession,
    as agent: ShortcutClient
) async throws -> AgentSession {
    let update = AgentSession.Update(plan: .set(steps))

    do {
        return try await agent.agentSessions(session.id).update(with: update, version: session.version)
    } catch ShortcutError.conflict {
        let current = try await agent.agentSessions(session.id).get()

        return try await agent.agentSessions(session.id).update(with: update, version: current.version)
    }
}

/// Links the pull request the agent opened, so people can open it from the session.
func linkThePullRequest(
    _ url: URL,
    on session: AgentSession,
    as agent: ShortcutClient
) async throws -> AgentSession {
    let link = AgentSession.Update.ExternalURL(label: "Pull request", url: url)

    return try await agent.agentSessions(session.id).update(
        with: AgentSession.Update(externalURLs: .set([link])), version: session.version)
}
