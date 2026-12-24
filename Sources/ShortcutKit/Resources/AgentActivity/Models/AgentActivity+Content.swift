extension AgentActivity {
    /// What an activity says, by its type.
    ///
    /// A type this version of the SDK does not know decodes to ``unknown(type:)`` and does not fail the page.
    public enum Content: Hashable, Sendable, Decodable {
        /// Something the agent is thinking, as Markdown.
        case thought(String)

        /// A step the agent took.
        case action(Action)

        /// A message from a person, as Markdown. Only people post prompts.
        case prompt(String)

        /// A question the agent asks the person, as Markdown. The session waits for the answer.
        case elicitation(String)

        /// The agent's final answer to the turn, as Markdown.
        case response(String)

        /// A report that the turn failed, as Markdown.
        case error(String)

        /// A type the SDK does not know.
        case unknown(type: String)

        /// A step the agent took.
        public struct Action: Hashable, Sendable {
            /// What the agent did, such as "Created Story".
            public let action: String

            /// What it did it to, such as the name of the story.
            public let parameter: String

            /// What came of it, when the agent said.
            public let result: String?

            public init(action: String, parameter: String, result: String? = nil) {
                self.action = action
                self.parameter = parameter
                self.result = result
            }
        }

        private enum CodingKeys: String, CodingKey {
            case type, body, action, parameter, result
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let type = try container.decode(String.self, forKey: .type)

            switch type {
            case "thought": self = .thought(try container.decode(String.self, forKey: .body))
            case "prompt": self = .prompt(try container.decode(String.self, forKey: .body))
            case "elicitation": self = .elicitation(try container.decode(String.self, forKey: .body))
            case "response": self = .response(try container.decode(String.self, forKey: .body))
            case "error": self = .error(try container.decode(String.self, forKey: .body))
            case "action":
                self = .action(
                    Action(
                        action: try container.decode(String.self, forKey: .action),
                        parameter: try container.decode(String.self, forKey: .parameter),
                        result: container.lenient(.result)
                    )
                )
            default: self = .unknown(type: type)
            }
        }
    }
}
