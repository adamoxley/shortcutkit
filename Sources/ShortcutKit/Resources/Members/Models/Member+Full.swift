import Foundation

extension Member {
    /// A member with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `email_address` nullable, because bot and application users have none, so it is the only
    /// optional property. A response that leaves any other field out fails to decode.
    ///
    /// The request leaves `fields` out, so the API returns every field. The ones ``Member/Field`` does not name, such as
    /// `agent`, are ignored. The embedded `teams` list holds the first few teams only: read its total for the count.
    public struct Full: FieldsModel, Equatable {
        public static var fields: Fields<Member.Field> {
            .all
        }

        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String

        /// The name used to mention the member, without the `@`.
        public let mentionName: String

        /// The member's email address, or `nil` when they have none.
        public let emailAddress: String?

        /// The member's role in the workspace.
        public let role: Role

        /// Whether the member's account is disabled.
        public let isDisabled: Bool

        /// When the member was created.
        public let createdAt: Date

        /// When the member last changed.
        public let updatedAt: Date

        /// The address of the member in the API.
        public let uri: URL

        /// The teams the member belongs to.
        public let teams: EmbeddedList<Team.Reference>

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            mentionName = try container.decode(String.self, forKey: .mentionName)
            emailAddress = try container.decodeIfPresent(String.self, forKey: .emailAddress)
            role = try container.decode(Role.self, forKey: .role)
            isDisabled = try container.decode(Bool.self, forKey: .isDisabled)
            createdAt = try container.decode(Date.self, forKey: .createdAt)
            updatedAt = try container.decode(Date.self, forKey: .updatedAt)
            uri = try container.decode(URL.self, forKey: .uri)
            teams = try container.decode(EmbeddedList<Team.Reference>.self, forKey: .teams)
        }
    }
}
