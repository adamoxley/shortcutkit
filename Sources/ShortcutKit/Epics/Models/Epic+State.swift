extension Epic {
    /// An epic's workflow state, such as "In Progress". `Epic.State.ID` identifies one.
    public enum State {
        /// The identifier of an epic state. The API's epic state ids are 64-bit integers.
        public typealias ID = Identifier<State, Int>

        /// What kind of state it is.
        ///
        /// The V4 spec does not list the values, so the cases below are the kinds Shortcut's workflow states have
        /// long had and are not confirmed against a response. Any other value decodes to ``unknown(_:)`` and encodes
        /// back unchanged.
        public enum Kind: UnknownSafeEnum {
            case unstarted
            case started
            case done
            case unknown(String)

            public init(rawValue: String) {
                switch rawValue {
                case "unstarted": self = .unstarted
                case "started": self = .started
                case "done": self = .done
                default: self = .unknown(rawValue)
                }
            }

            public var rawValue: String {
                switch self {
                case .unstarted: "unstarted"
                case .started: "started"
                case .done: "done"
                case .unknown(let value): value
                }
            }
        }

        /// The minimal state an epic embeds. The field set is proposed and may change.
        public struct Reference: Decodable, Sendable, Hashable {
            /// The state's identifier.
            public let id: State.ID

            /// The state's name.
            public let name: String?

            /// What kind of state it is.
            public let kind: Kind?

            private enum CodingKeys: String, CodingKey {
                case id, name
                case kind = "type"
            }

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                id = try container.decode(State.ID.self, forKey: .id)
                name = container.lenient(.name)
                kind = container.lenient(.kind)
            }
        }
    }
}
