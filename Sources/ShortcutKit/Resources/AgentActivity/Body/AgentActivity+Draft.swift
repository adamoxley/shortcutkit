import Foundation

extension AgentActivity {
    /// A step of an agent's work, ready to post to a session.
    ///
    /// A draft is made with one of the functions below, and each throws before anything is sent when a field is outside
    /// what the API takes, so one `try` before the call covers it. A person's prompt is not a draft, because only people
    /// send prompts.
    ///
    /// ```swift
    /// let draft = try AgentActivity.Draft.thought("Reading the Story and the Stories linked to it.", isEphemeral: true)
    /// ```
    public struct Draft: Hashable, Sendable {
        enum Kind: Hashable, Sendable {
            case thought(String, isEphemeral: Bool)
            case action(Content.Action, isEphemeral: Bool)
            case question(String, Ask?)
            case response(String)
            case error(String)
        }

        /// What a question asks of the person besides an answer in words.
        enum Ask: Hashable, Sendable {
            case choose([Signal.Option])
            case signIn(URL)
        }

        let kind: Kind

        /// Something the agent is thinking.
        ///
        /// - Parameters:
        ///   - text: Markdown, 1 to 32,768 characters.
        ///   - isEphemeral: Whether the agent's next activity replaces this one, to show progress that the next step
        ///     replaces.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `body`.
        public static func thought(_ text: String, isEphemeral: Bool = false) throws -> Draft {
            try validate(AgentSession.violation(ofBody: text))

            return Draft(kind: .thought(text, isEphemeral: isEphemeral))
        }

        /// A step the agent took.
        ///
        /// - Parameters:
        ///   - action: What the agent did, such as "Created Story". At most 512 characters.
        ///   - parameter: What it did it to, such as the name of the story. At most 8192 characters.
        ///   - result: What came of it. At most 32,768 characters.
        ///   - isEphemeral: Whether the agent's next activity replaces this one.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming each field outside its limit.
        public static func action(
            _ action: String,
            on parameter: String,
            result: String? = nil,
            isEphemeral: Bool = false
        ) throws -> Draft {
            try validate(
                limit(action, named: "action", atMost: 512),
                limit(parameter, named: "parameter", atMost: 8192),
                result.flatMap { limit($0, named: "result", atMost: 32_768) }
            )

            return Draft(
                kind: .action(.init(action: action, parameter: parameter, result: result), isEphemeral: isEphemeral))
        }

        /// A question for the person, answered in words. The session waits for the answer, which has no time limit.
        ///
        /// - Parameter text: Markdown, 1 to 32,768 characters.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `body`.
        public static func question(_ text: String) throws -> Draft {
            try validate(AgentSession.violation(ofBody: text))

            return Draft(kind: .question(text, nil))
        }

        /// A question that offers buttons. The text of the one the person clicks is the body of their answer.
        ///
        /// - Parameters:
        ///   - text: Markdown, 1 to 32,768 characters.
        ///   - choices: 1 to 20 buttons, each with a label of at most 256 characters and a value of at most 1024.
        ///     No value appears twice.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming each field outside its limit.
        public static func question(_ text: String, choices: [Signal.Option]) throws -> Draft {
            var violations = [AgentSession.violation(ofBody: text)]

            if !(1...20).contains(choices.count) {
                violations.append(.init(name: "signal_metadata", reason: "must have 1 to 20 options"))
            }

            if choices.contains(where: { $0.label.count > 256 }) {
                violations.append(.init(name: "signal_metadata", reason: "a label must be at most 256 characters"))
            }

            if choices.contains(where: { $0.value.count > 1024 }) {
                violations.append(.init(name: "signal_metadata", reason: "a value must be at most 1024 characters"))
            }

            if Set(choices.map(\.value)).count != choices.count {
                violations.append(.init(name: "signal_metadata", reason: "a value must not appear twice"))
            }

            try validate(violations)

            return Draft(kind: .question(text, .choose(choices)))
        }

        /// A question that asks the person to sign in to an account in your service before the agent can go on.
        ///
        /// - Parameters:
        ///   - text: Markdown, 1 to 32,768 characters.
        ///   - url: Where the person signs in. It must be an https address of at most 2048 characters.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming each field outside its limit.
        public static func question(_ text: String, signInAt url: URL) throws -> Draft {
            var violations = [AgentSession.violation(ofBody: text)]

            if url.scheme != "https" || url.absoluteString.count > 2048 {
                violations.append(
                    .init(name: "signal_metadata", reason: "the url must be https and at most 2048 characters"))
            }

            try validate(violations)

            return Draft(kind: .question(text, .signIn(url)))
        }

        /// The agent's final answer to the turn. The turn is over once it is posted.
        ///
        /// - Parameter text: Markdown, 1 to 32,768 characters.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `body`.
        public static func response(_ text: String) throws -> Draft {
            try validate(AgentSession.violation(ofBody: text))

            return Draft(kind: .response(text))
        }

        /// A report that the turn failed. The turn is over once it is posted.
        ///
        /// - Parameter text: Markdown, 1 to 32,768 characters.
        /// - Throws: ``ShortcutError/validation(fields:response:)`` naming `body`.
        public static func error(_ text: String) throws -> Draft {
            try validate(AgentSession.violation(ofBody: text))

            return Draft(kind: .error(text))
        }

        private static func limit(_ text: String, named name: String, atMost count: Int) -> ShortcutError.Field? {
            text.count <= count ? nil : .init(name: name, reason: "must be at most \(count) characters")
        }

        private static func validate(_ violations: ShortcutError.Field?...) throws {
            try validate(violations)
        }

        private static func validate(_ violations: [ShortcutError.Field?]) throws {
            let found = violations.compactMap { $0 }

            guard found.isEmpty else {
                throw ShortcutError.validation(fields: found, response: nil)
            }
        }
    }
}
