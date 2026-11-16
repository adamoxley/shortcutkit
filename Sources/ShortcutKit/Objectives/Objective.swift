/// An objective. Its projections nest here, and `Objective.ID` identifies one.
public enum Objective {
    /// The identifier of an objective. The API's objective ids are 64-bit integers.
    public typealias ID = Identifier<Objective, Int>

    /// The minimal objective that other resources embed, such as an epic's objectives.
    ///
    /// The field set is proposed and may change.
    public struct Reference: Decodable, Sendable, Hashable {
        /// The objective's identifier.
        public let id: Objective.ID

        /// The objective's name.
        public let name: String?

        private enum CodingKeys: String, CodingKey {
            case id, name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Objective.ID.self, forKey: .id)
            name = container.lenient(.name)
        }
    }
}
