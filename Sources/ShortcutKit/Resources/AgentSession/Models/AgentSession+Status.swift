extension AgentSession {
    /// Where a session's current turn stands.
    ///
    /// Any other value decodes to ``unknown(_:)`` and encodes back unchanged.
    public enum Status: UnknownSafeEnum {
        /// A turn started and the agent has not posted to it yet.
        case pending

        /// The agent posted a thought or an action.
        case active

        /// The agent asked a question and is waiting for the answer.
        case awaitingInput

        /// The agent gave its final response to the turn.
        case complete

        /// The agent reported an error, or Shortcut ended the turn.
        case error

        /// The agent has been silent for 30 minutes. Posting again makes the session ``active``.
        case stale

        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "pending": self = .pending
            case "active": self = .active
            case "awaiting_input": self = .awaitingInput
            case "complete": self = .complete
            case "error": self = .error
            case "stale": self = .stale
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .pending: "pending"
            case .active: "active"
            case .awaitingInput: "awaiting_input"
            case .complete: "complete"
            case .error: "error"
            case .stale: "stale"
            case .unknown(let value): value
            }
        }
    }
}
