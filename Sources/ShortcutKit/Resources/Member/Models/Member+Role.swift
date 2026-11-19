extension Member {
    /// A member's role in the workspace.
    ///
    /// The V4 spec does not list the values, so the cases below are the roles Shortcut has long used and are not
    /// confirmed against a response. Any other value decodes to ``unknown(_:)`` and encodes back unchanged.
    public enum Role: UnknownSafeEnum {
        case owner
        case admin
        case member
        case observer
        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "owner": self = .owner
            case "admin": self = .admin
            case "member": self = .member
            case "observer": self = .observer
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .owner: "owner"
            case .admin: "admin"
            case .member: "member"
            case .observer: "observer"
            case .unknown(let value): value
            }
        }
    }
}
