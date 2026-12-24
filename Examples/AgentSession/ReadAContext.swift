import Foundation
import ShortcutKit

// A session's context is the text of the story or epic it is on, as it is now. It is read again on every call, so it
// follows what people change in the story. The comment that started the session is only there when a comment did.

/// Prints what an agent would read about the story a session is on, and says when the API cut it short.
func printWhatASessionIsAbout(_ id: AgentSession.ID, with client: ShortcutClient) async throws {
    let context = try await client.agentSessions(id).context()

    print(context.text)

    if context.truncated {
        print("The API cut the text to fit its limit.")
    }

    if let comment = context.commentText {
        print("Started by a comment: \(comment)")
    }
}
