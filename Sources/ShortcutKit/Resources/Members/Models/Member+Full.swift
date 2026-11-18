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
        public let disabled: Bool

        /// When the member was created.
        public let createdAt: Date

        /// When the member last changed.
        public let updatedAt: Date

        /// The address of the member in the API.
        public let uri: URL

        /// The teams the member belongs to.
        public let teams: EmbeddedList<Team.Slim>

        public init(from decoder: any Decoder) throws {
            let container = try FieldContainer<Field>(decoder)

            id = try container.decode(Field.id)
            name = try container.decode(Field.name)
            mentionName = try container.decode(Field.mentionName)
            emailAddress = try container.decode(Field.emailAddress)
            role = try container.decode(Field.role)
            disabled = try container.decode(Field.disabled)
            createdAt = try container.decode(Field.createdAt)
            updatedAt = try container.decode(Field.updatedAt)
            uri = try container.decode(Field.uri)
            teams = try container.decode(Field.teams)
        }
    }
}
