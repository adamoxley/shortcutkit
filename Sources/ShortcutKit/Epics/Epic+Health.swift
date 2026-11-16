import Foundation

extension Epic {
    /// An epic's health. `Epic.Health.ID` identifies one update.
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

        /// The minimal health update an epic embeds. The field set is proposed and may change.
        public struct Reference: Decodable, Sendable, Hashable {
            /// The update's identifier.
            public let id: Health.ID

            /// How the epic was doing.
            public let status: Status?

            /// When the update was made.
            public let createdAt: Date?

            private enum CodingKeys: String, CodingKey {
                case id, status
                case createdAt = "created_at"
            }

            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                id = try container.decode(Health.ID.self, forKey: .id)
                status = container.lenient(.status)
                createdAt = container.lenient(.createdAt)
            }
        }
    }
}
