import Foundation
import ShortcutKit

// A prompt is a person's message to an agent's session, so it is sent with a person's token. It names the session's
// current turn, and it carries an idempotency key. The API stores what a key made, so a repeat of the same request with
// the same key writes nothing twice. Make the key once, before the first attempt, and keep it for any retry.

/// Sends a message to a session, which starts its next turn.
func askAnAgentForMore(in id: AgentSession.ID, with client: ShortcutClient) async throws -> AgentActivity {
    let session = try await client.agentSessions(id).get()
    let prompt = try AgentSession.Prompt.message("Also add a Story for the CSV export.")

    return try await client.agentSessions(id).prompt(
        prompt, turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())
}

/// Answers the question an agent is waiting on by choosing one of the buttons it offered. The answer carries the choice's
/// value, and it names the question, so the API knows which one it answers. It returns `nil` when nothing is waiting
/// for an answer, or the agent isn't offering that button.
func answerAnAgentsQuestion(
    in id: AgentSession.ID,
    choosing label: String,
    with client: ShortcutClient
) async throws -> AgentActivity? {
    let session = try await client.agentSessions(id).get()

    guard session.status == .awaitingInput else {
        return nil
    }

    var question: AgentActivity?

    for try await activity in client.agentSessions(id).activities.all() {
        if case .elicitation = activity.content {
            question = activity
        }
    }

    guard
        let question,
        let signal = question.signal,
        case .select(let options) = signal,
        let choice = options.first(where: { $0.label == label })
    else {
        return nil
    }

    let answer = try AgentSession.Prompt.answer(choice.value, to: question.id)

    do {
        return try await client.agentSessions(id).prompt(
            answer, turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())
    } catch ShortcutError.conflict {
        // Someone else answered, or the session moved to another turn, since the session was read.
        return nil
    }
}

/// Asks an agent to stop what it is doing. It posts a final response or an error, and the session stays open for the
/// next prompt.
func stopAnAgent(in id: AgentSession.ID, with client: ShortcutClient) async throws -> AgentActivity {
    let session = try await client.agentSessions(id).get()

    return try await client.agentSessions(id).prompt(
        try .stop("Stop, please."), turn: session.turn, idempotencyKey: AgentSession.IdempotencyKey())
}
