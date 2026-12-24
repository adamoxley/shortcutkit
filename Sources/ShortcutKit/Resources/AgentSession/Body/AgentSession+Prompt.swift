import Foundation

extension AgentSession {
    /// A message from a person to an agent's session.
    ///
    /// A prompt is made with one of three functions, and each throws before anything is sent when the text is empty or
    /// longer than the API takes, so one `try` before the call covers it.
    ///
    /// ```swift
    /// let prompt = try AgentSession.Prompt.message("Also add a Story for the CSV export.")
    /// ```
    public struct Prompt: Hashable, Sendable {
        enum Kind: Hashable, Sendable {
            case message
            case answer(question: AgentActivity.ID)
            case stop
        }

        let text: String
        let kind: Kind

        /// A message that starts the next turn.
        ///
        /// - Parameter text: Markdown, 1 to 32,768 characters.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `body`.
        public static func message(_ text: String) throws -> Prompt {
            try Prompt(text: text, kind: .message)
        }

        /// An answer to a question the agent asked, which starts the next turn.
        ///
        /// - Parameters:
        ///   - text: Markdown, 1 to 32,768 characters. For a question with choices it is the value of the choice.
        ///   - question: The ``AgentActivity/id`` of the elicitation being answered. It must be the latest open
        ///     question, or the API answers with a ``ShortcutError/conflict(_:)``.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `body`.
        public static func answer(_ text: String, to question: AgentActivity.ID) throws -> Prompt {
            try Prompt(text: text, kind: .answer(question: question))
        }

        /// A request that the agent stop the current turn and post a final response or an error. It starts no new turn.
        ///
        /// - Parameter text: Markdown, 1 to 32,768 characters.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `body`.
        public static func stop(_ text: String) throws -> Prompt {
            try Prompt(text: text, kind: .stop)
        }

        private init(text: String, kind: Kind) throws {
            if let violation = AgentSession.violation(ofBody: text) {
                throw ShortcutError.validation(fields: [violation], response: nil)
            }

            self.text = text
            self.kind = kind
        }
    }
}
