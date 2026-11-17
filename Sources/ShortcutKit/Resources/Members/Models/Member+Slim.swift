import Foundation

extension Member {
    /// The smallest form of a member: an identifier and a name.
    ///
    /// Other resources embed it, such as an epic's owners, and a member operation returns it for ``Shape/slim``.
    ///
    /// Decoding is lenient, so `name` is optional: if the response leaves it out, sends null or sends an unexpected
    /// type, it reads as `nil`, the page still decodes, and the client's observer is told. Only `id` is required.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Member.Field> {
            [.name]
        }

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
            name = container.field(.name)
        }
    }
}
