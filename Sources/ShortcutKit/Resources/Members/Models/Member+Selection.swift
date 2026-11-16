import Foundation

extension Member {
    /// A member with the fields the caller chose.
    ///
    /// Every property but `id` is optional, because the fields are picked at run time with ``Shape/fields(_:)`` and
    /// the compiler cannot know which were asked for. A property is `nil` when it was not asked for, or when the API
    /// sent null, as it can for `email_address`. For a model whose properties are not optional, use ``Slim`` or
    /// ``Full``.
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
            emailAddress = container.lenient(.emailAddress)
            role = container.lenient(.role)
            isDisabled = container.lenient(.isDisabled)
            createdAt = container.lenient(.createdAt)
            updatedAt = container.lenient(.updatedAt)
            uri = container.lenient(.uri)
            teams = container.lenient(.teams)
        }
    }
}
