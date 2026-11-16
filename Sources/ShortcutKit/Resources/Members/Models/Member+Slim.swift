import Foundation

extension Member {
    /// The smallest form of a member: an identifier and a name.
    ///
    /// Other resources embed it, such as an epic's owners, and a member operation returns it for ``Shape/slim``.
    ///
    /// The V4 spec requires `name` on this shape, and every embedded member in a live workspace had one, so it is read
    /// strictly. A slim member without a name fails to decode, and so does the epic or page that holds it.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Member.Field> {
            [.name]
        }

        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String

        public init(id: Member.ID, name: String) {
            self.id = id
            self.name = name
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
        }
    }
}
