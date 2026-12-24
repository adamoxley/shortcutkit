extension AgentSession {
    /// One step of an agent's plan.
    public struct PlanItem: Hashable, Sendable, Decodable {
        /// How far a step has got.
        ///
        /// Any other value decodes to ``unknown(_:)`` and encodes back unchanged.
        public enum Status: UnknownSafeEnum {
            case pending
            case inProgress
            case completed
            case cancelled
            case unknown(String)

            public init(rawValue: String) {
                switch rawValue {
                case "pending": self = .pending
                case "in_progress": self = .inProgress
                case "completed": self = .completed
                case "canceled": self = .cancelled
                default: self = .unknown(rawValue)
                }
            }

            public var rawValue: String {
                switch self {
                case .pending: "pending"
                case .inProgress: "in_progress"
                case .completed: "completed"
                case .cancelled: "canceled"
                case .unknown(let value): value
                }
            }
        }

        /// What the step is.
        public let content: String

        /// How far the step has got.
        public let status: Status

        public init(content: String, status: Status) {
            self.content = content
            self.status = status
        }
    }
}
