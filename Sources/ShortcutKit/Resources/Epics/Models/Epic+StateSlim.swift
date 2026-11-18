import Foundation

extension Epic.State {
    /// The API's `EpicStateSlim`: an identifier, a name and a kind.
    ///
    /// An epic embeds it as its state, and the workflow embeds it as its default state. An epic state operation returns
    /// it when no shape is given or for ``Shape/slim``.
    ///
    /// The V4 spec requires every one of these on `EpicStateSlim`, so they are read strictly. A slim state that leaves
    /// one out fails to decode, and so does the epic or page that holds it.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Epic.State.Field> {
            [.name, .kind]
        }

        /// The state's identifier.
        public let id: Epic.State.ID

        /// The state's name, such as "In Progress".
        public let name: String

        /// What kind of state it is.
        public let kind: Kind

        public init(id: Epic.State.ID, name: String, kind: Kind) {
            self.id = id
            self.name = name
            self.kind = kind
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.State.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            kind = try container.decode(Kind.self, forKey: .kind)
        }
    }
}
