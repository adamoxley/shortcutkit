extension Member {
    /// The minimal member that other resources embed, such as an epic's owners.
    ///
    /// The V4 spec marks `name` required on this shape, but it is read leniently, so one unexpected value cannot fail
    /// the epic or the page it arrives in. The field set is proposed and may change.
    public struct Reference: Decodable, Sendable, Hashable {
        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String?

        public init(id: Member.ID, name: String?) {
            self.id = id
            self.name = name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = container.lenient(.name)
        }
    }
}
