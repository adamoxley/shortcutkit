import Foundation
import ShortcutKit

// An agent's work on a story or an epic is a session. These read the sessions on a story. A person's token sees the
// sessions visible to them, and an agent's token sees only its own. A list is newest first and takes no `fields`.

/// Prints each session on a story with where its current turn stands.
func printTheSessionsOnAStory(_ id: Story.ID, with client: ShortcutClient) async throws {
    for try await session in client.agentSessions.all(on: .story(id)) {
        print("Session \(session.id) is on turn \(session.turn): \(describe(session.status))")
    }
}

/// Describes where a session's turn stands, and passes a status newer than this version of the SDK through as it is.
func describe(_ status: AgentSession.Status) -> String {
    switch status {
    case .pending:
        return "waiting for the agent to start"
    case .active:
        return "working"
    case .awaitingInput:
        return "waiting for an answer"
    case .complete:
        return "finished"
    case .error:
        return "failed"
    case .stale:
        return "silent for a while"
    case .unknown(let status):
        return status
    }
}

/// The sessions on an epic that are waiting for an answer.
func sessionsWaitingForAnAnswer(on epic: Epic.ID, with client: ShortcutClient) async throws -> [AgentSession] {
    var waiting: [AgentSession] = []

    for try await session in client.agentSessions.all(on: .epic(epic)) where session.status == .awaitingInput {
        waiting.append(session)
    }

    return waiting
}

/// Gets one session, for example one found in a list, to see its plan and the links the agent attached.
func printASessionsPlan(_ id: AgentSession.ID, with client: ShortcutClient) async throws {
    let session = try await client.agentSessions(id).get()

    for item in session.plan {
        print("\(item.status): \(item.content)")
    }

    for link in session.externalURLs {
        print("\(link.label): \(link.url)")
    }
}
