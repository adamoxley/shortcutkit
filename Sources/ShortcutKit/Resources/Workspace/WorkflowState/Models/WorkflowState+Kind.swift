extension WorkflowState {
    /// What type of state it is. The spec's description of `type` lists `backlog`, `unstarted`, `started` and `done`.
    ///
    /// Any other value decodes to ``unknown(_:)`` and encodes back unchanged.
    public enum Kind: UnknownSafeEnum {
        case backlog
        case unstarted
        case started
        case done
        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "backlog": self = .backlog
            case "unstarted": self = .unstarted
            case "started": self = .started
            case "done": self = .done
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .backlog: "backlog"
            case .unstarted: "unstarted"
            case .started: "started"
            case .done: "done"
            case .unknown(let value): value
            }
        }
    }
}
