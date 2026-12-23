import Foundation
import ShortcutKit

// A session's activities are what was said in it, oldest first: a person's prompts and the agent's thoughts, actions,
// questions, responses and errors. Each has a sequence number, which is what a later read asks to come after.

/// Prints a session as a transcript.
func printTheTranscript(of id: AgentSession.ID, with client: ShortcutClient) async throws {
    for try await activity in client.agentSessions(id).activities.all() {
        print("\(activity.sequence) (turn \(activity.turn)): \(line(for: activity.content))")

        if case .select(let options) = activity.signal {
            print("  Choices: \(options.map(\.label).joined(separator: ", "))")
        }
    }
}

/// One line of the transcript, with a type newer than this version of the SDK shown by its name.
func line(for content: AgentActivity.Content) -> String {
    switch content {
    case .prompt(let body):
        return "Person: \(body)"
    case .thought(let body):
        return "Thinking: \(body)"
    case .action(let step):
        return "\(step.action): \(step.parameter)"
    case .elicitation(let body):
        return "Asks: \(body)"
    case .response(let body):
        return "Answers: \(body)"
    case .error(let body):
        return "Failed: \(body)"
    case .unknown(let type):
        return "Something new: \(type)"
    }
}

/// What the agent posted since the last activity that was read, for a program that checks on a session now and then.
func activitiesSince(
    _ last: Int,
    in id: AgentSession.ID,
    with client: ShortcutClient
) async throws -> [AgentActivity] {
    try await client.agentSessions(id).activities.list(after: last).items
}
