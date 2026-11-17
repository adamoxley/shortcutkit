import Foundation

extension Member {
    /// A member with every field the API describes.
    ///
    /// The request leaves `fields` out, so the API returns every field. Every property but `id` is optional, because
    /// decoding is lenient: a field the response leaves out, sends as null or sends as a value of an unexpected type
    /// reads as `nil`, and the member and its page still decode. Each of those is reported to the client's observer
    /// when it is not expected: a field missing, null where the spec does not allow null, or of the wrong type.
    /// `emailAddress` is not reported when it is null, because bot and application users have none.
    ///
    /// The ones ``Member/Field`` does not name, such as `agent`, are ignored. The embedded `teams` list holds the first
    /// few teams only: read its total for the count. For properties that are not optional, define your own model.
    public struct Full: FieldsModel, Equatable {
        public static var fields: Fields<Member.Field> {
            .all
        }

        /// The member's identifier.
        public let id: Member.ID

        /// The member's name.
        public let name: String?

        /// The name used to mention the member, without the `@`.
        public let mentionName: String?

        /// The member's email address, or `nil` when there is none or the API did not send it.
        public let emailAddress: String?

        /// The member's role in the workspace.
        public let role: Role?

        /// Whether the member's account is disabled.
        public let isDisabled: Bool?

        /// When the member was created.
        public let createdAt: Date?

        /// When the member last changed.
        public let updatedAt: Date?

        /// The address of the member in the API.
        public let uri: URL?

        /// The teams the member belongs to.
        public let teams: EmbeddedList<Team.Reference>?

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = container.field(.name)
            mentionName = container.field(.mentionName)
            emailAddress = container.field(.emailAddress, nullable: true)
            role = container.field(.role)
            isDisabled = container.field(.isDisabled)
            createdAt = container.field(.createdAt)
            updatedAt = container.field(.updatedAt)
            uri = container.field(.uri)
            teams = container.field(.teams)
        }
    }
}
