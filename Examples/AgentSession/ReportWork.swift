import Foundation
import ShortcutKit

// An agent reports its work to a session as activities: thoughts and actions while it works, a question when it needs an
// answer, and a response or an error to end the turn. Each names the session's current turn, which the agent takes from
// the event it was told about, and carries an idempotency key that is made once and kept for a retry. Posting needs the
// agent's own token.

/// Reports a step as it happens, then ends the turn with the answer.
func reportAndAnswer(on session: AgentSession, as agent: ShortcutClient) async throws {
    let activities = agent.agentSessions(session.id).activities

    // A thought marked ephemeral is replaced by the agent's next activity, so it shows progress without piling up.
    _ = try await activities.post(
        try .thought("Reading the Story and the Stories linked to it.", isEphemeral: true),
        turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())

    _ = try await activities.post(
        try .action("Created Story", on: "Add CSV export to the billing page", result: "Created SC-125."),
        turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())

    // A response ends the turn, and the API refuses further activities until a person prompts the session again.
    _ = try await activities.post(
        try .response("I split this Story into SC-124 and SC-125."),
        turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())
}

/// Asks the person where something should go, and waits. The session shows the choices as buttons, and the answer arrives
/// as a prompt whose text is the value of the button.
func askWhereToPutTheNewStories(on session: AgentSession, as agent: ShortcutClient) async throws {
    let choices: [AgentActivity.Signal.Option] = [
        .init(label: "Current Iteration", value: "current"),
        .init(label: "Backlog", value: "backlog"),
    ]

    _ = try await agent.agentSessions(session.id).activities.post(
        try .question("Where should the new Stories go?", choices: choices),
        turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())
}

/// Posts an activity, and returns `nil` when the session no longer takes it.
func postWhileTheTurnIsCurrent(
    _ draft: AgentActivity.Draft,
    on session: AgentSession,
    as agent: ShortcutClient
) async throws -> AgentActivity? {
    do {
        return try await agent.agentSessions(session.id).activities.post(
            draft, turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())
    } catch ShortcutError.conflict {
        // A person prompted the session so the turn is a new one, or the turn is over, or the session is closed.
        return nil
    }
}
