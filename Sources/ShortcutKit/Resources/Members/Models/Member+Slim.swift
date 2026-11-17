import Foundation

extension Member {
    /// The API's `MemberSlim`: an identifier, a name, and the member's address in the API.
    ///
    /// Other resources embed it, such as an epic's owners, and a member operation returns it for ``Shape/slim``.
    ///
    /// The V4 spec requires every one of these on `MemberSlim`, so they are read strictly. A slim member that leaves one
    /// out fails to decode, and so does the epic or page that holds it.
    public struct Slim: FieldsModel, Hashable {
        public static var fields: Fields<Member.Field> {
            [.name, .uri]
        }

        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String

        /// The address of the member in the API.
        public let uri: URL

        public init(id: Member.ID, name: String, uri: URL) {
            self.id = id
            self.name = name
            self.uri = uri
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            uri = try container.decode(URL.self, forKey: .uri)
        }
    }
}
