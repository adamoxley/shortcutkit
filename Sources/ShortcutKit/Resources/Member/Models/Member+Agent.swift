extension Member {
    /// The capabilities of an agent member.
    public struct Agent: Hashable, Sendable, Decodable {
        /// Whether the agent can be assigned to stories and epics.
        public let isAssignable: Bool

        /// Whether the agent can be mentioned in comments and descriptions.
        public let isMentionable: Bool

        private enum CodingKeys: String, CodingKey {
            case isAssignable = "assignable"
            case isMentionable = "mentionable"
        }
    }
}
