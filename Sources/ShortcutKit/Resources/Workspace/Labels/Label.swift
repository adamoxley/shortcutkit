/// A label. Its projections nest here, and `Label.ID` identifies one.
public enum Label {
    /// The identifier of a label. The API's label ids are 64-bit integers.
    public typealias ID = Identifier<Label, Int>

    /// The minimal label that other resources embed, such as an epic's labels.
    ///
    /// The field set is proposed and may change.
    public struct Reference: Decodable, Sendable, Hashable {
        /// The label's identifier.
        public let id: Label.ID

        /// The label's name.
        public let name: String?

        private enum CodingKeys: String, CodingKey {
            case id, name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Label.ID.self, forKey: .id)
            name = container.lenient(.name)
        }
    }
}
