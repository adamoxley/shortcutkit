import Foundation

extension Member {
    /// A member with the fields the caller chose.
    ///
    /// Every property but `id` is optional, because decoding is lenient and the fields are picked at run time with
    /// ``Shape/fields(_:)``. A property is `nil` when it was not asked for, or when the response leaves it out, sends
    /// null or sends a value of an unexpected type. A field that was asked for and is missing, null where the spec does
    /// not allow null, or of the wrong type is reported to the client's observer. `email_address` is not reported when
    /// it is null, because bot and application users have none. For properties that are not optional, define your own
    /// model.
    public struct Selection: Identifiable, Equatable, Sendable, Decodable {
        /// The member's identifier. It is always asked for.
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
            name = container.lenient(.name)
            mentionName = container.lenient(.mentionName)
            emailAddress = container.lenient(.emailAddress, nullable: true)
            role = container.lenient(.role)
            isDisabled = container.lenient(.isDisabled)
            createdAt = container.lenient(.createdAt)
            updatedAt = container.lenient(.updatedAt)
            uri = container.lenient(.uri)
            teams = container.lenient(.teams)
        }
    }
}
