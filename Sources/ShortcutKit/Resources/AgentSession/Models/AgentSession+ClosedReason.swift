extension AgentSession {
    /// Why a session closed. A closed session refuses every write.
    ///
    /// Any other value decodes to ``unknown(_:)`` and encodes back unchanged.
    public enum ClosedReason: UnknownSafeEnum {
        /// The agent unsubscribed from session events, or had no webhook URL when an event was to be delivered.
        case installationUnavailable

        /// The agent was turned off or removed in the workspace, or the story or epic was deleted.
        case accessRevoked

        /// A stop request went unanswered. Shortcut no longer closes a session for this, and a session closed for it
        /// in the past keeps the reason.
        case stopTimedOut

        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "installation_unavailable": self = .installationUnavailable
            case "access_revoked": self = .accessRevoked
            case "stop_timed_out": self = .stopTimedOut
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .installationUnavailable: "installation_unavailable"
            case .accessRevoked: "access_revoked"
            case .stopTimedOut: "stop_timed_out"
            case .unknown(let value): value
            }
        }
    }
}
