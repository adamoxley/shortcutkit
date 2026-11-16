import Foundation

/// A team. Its projections nest here, and `Team.ID` identifies one.
public enum Team {
    /// The identifier of a team. The API's team ids are UUIDs.
    public typealias ID = Identifier<Team, UUID>

    /// The minimal team that other resources embed, such as an epic's teams.
    ///
    /// The field set is proposed and may change.
    public struct Reference: Decodable, Sendable, Hashable {
        /// The team's identifier.
        public let id: Team.ID

        /// The team's name.
        public let name: String?

        private enum CodingKeys: String, CodingKey {
            case id, name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Team.ID.self, forKey: .id)
            name = container.lenient(.name)
        }
    }
}
