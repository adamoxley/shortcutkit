import Foundation

extension Epic {
    /// An epic's health. Its models nest here, and `Epic.Health.ID` identifies one update.
    public enum Health {
        /// The identifier of a health update. The API's health ids are UUIDs.
        public typealias ID = Identifier<Health, UUID>

        /// How an epic is doing.
        ///
        /// The raw values are the exact strings the API uses, which contain spaces. Any other value decodes to
        /// ``unknown(_:)`` and encodes back unchanged.
        public enum Status: UnknownSafeEnum {
            case atRisk
            case onTrack
            case offTrack
            case noHealth
            case unknown(String)

            public init(rawValue: String) {
                switch rawValue {
                case "At Risk": self = .atRisk
                case "On Track": self = .onTrack
                case "Off Track": self = .offTrack
                case "No Health": self = .noHealth
                default: self = .unknown(rawValue)
                }
            }

            public var rawValue: String {
                switch self {
                case .atRisk: "At Risk"
                case .onTrack: "On Track"
                case .offTrack: "Off Track"
                case .noHealth: "No Health"
                case .unknown(let value): value
                }
            }
        }
    }
}
