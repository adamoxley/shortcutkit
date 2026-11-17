import Foundation

extension Member {
    /// A member with the fields the caller chose.
    ///
    /// Every property but `id` is optional, because the fields are picked at run time with ``Shape/fields(_:)`` and the
    /// compiler cannot know which were asked for. A property is `nil` when it was not asked for. A field that was asked
    /// for is read as the spec says it is: if the spec does not allow null, the field must be there and not null, or
    /// decoding throws ``ShortcutError/decoding(_:)``, as it does for ``Slim`` and ``Full``. `email_address` is `nil`
    /// when it is missing or null, because bot and application users have none. For properties that are not optional,
    /// define your own model.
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
            name = try container.selected(.name)
            mentionName = try container.selected(.mentionName)
            emailAddress = try container.selected(.emailAddress, nullable: true)
            role = try container.selected(.role)
            isDisabled = try container.selected(.isDisabled)
            createdAt = try container.selected(.createdAt)
            updatedAt = try container.selected(.updatedAt)
            uri = try container.selected(.uri)
            teams = try container.selected(.teams)
        }
    }
}
