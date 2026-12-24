extension AgentSession {
    /// What an agent can read of the story or epic a session is on.
    ///
    /// ```swift
    /// let context = try await client.agentSessions(id).context()
    /// ```
    public struct Context: Hashable, Sendable, Decodable {
        /// The story's or epic's id and name followed by its description. It holds at most 16,000 characters.
        public let text: String

        /// Whether the API cut ``text`` to fit its limit.
        public let truncated: Bool

        /// The story's or epic's name, when the API gave it.
        public let entityName: String?

        /// The comment that started the session, when a comment started it. It holds at most 32,768 characters.
        public let commentText: String?

        private enum CodingKeys: String, CodingKey {
            case text, truncated
            case entityName = "entity_name"
            case commentText = "comment_text"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            text = try container.decode(String.self, forKey: .text)
            truncated = try container.decode(Bool.self, forKey: .truncated)
            entityName = container.lenient(.entityName)
            commentText = container.lenient(.commentText)
        }
    }
}
