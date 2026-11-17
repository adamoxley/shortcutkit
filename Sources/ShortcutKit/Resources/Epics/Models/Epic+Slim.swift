import Foundation

extension Epic {
    /// The smallest form of an epic: an identifier and a name.
    ///
    /// An epic operation returns it when no shape is given, or for ``Shape/slim``.
    ///
    /// The V4 spec requires `name` on this shape, so it is read strictly. A slim epic without a name fails to decode,
    /// and so does the page that holds it.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Epic.Field> {
            [.name]
        }

        /// The epic's identifier.
        public let id: Epic.ID

        /// The epic's name.
        public let name: String

        public init(id: Epic.ID, name: String) {
            self.id = id
            self.name = name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
        }
    }
}
