import Foundation

extension Epic {
    /// The smallest form of an epic: an identifier and a name.
    ///
    /// An epic operation returns it when no shape is given, or for ``Shape/slim``.
    ///
    /// Decoding is lenient, so `name` is optional: if the response leaves it out, sends null or sends an unexpected
    /// type, it reads as `nil`, the page still decodes, and the client's observer is told. Only `id` is required.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Epic.Field> {
            [.name]
        }

        /// The epic's identifier.
        public let id: Epic.ID

        /// The epic's name.
        public let name: String?

        public init(id: Epic.ID, name: String?) {
            self.id = id
            self.name = name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.ID.self, forKey: .id)
            name = container.field(.name)
        }
    }
}
