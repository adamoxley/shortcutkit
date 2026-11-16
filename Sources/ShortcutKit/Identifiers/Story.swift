/// A story. Its projections and operations are nested here, and `Story.ID` identifies one.
public enum Story {
    /// The identifier of a story. The API's story ids are 64-bit integers.
    public typealias ID = Identifier<Story, Int>

    /// The minimal story that other resources embed, such as the stories in an epic.
    ///
    /// The field set is proposed and may change.
    public struct Reference: Decodable, Sendable, Hashable {
        /// The story's identifier.
        public let id: Story.ID

        /// The story's name.
        public let name: String?

        private enum CodingKeys: String, CodingKey {
            case id, name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Story.ID.self, forKey: .id)
            name = container.lenient(.name)
        }
    }
}
