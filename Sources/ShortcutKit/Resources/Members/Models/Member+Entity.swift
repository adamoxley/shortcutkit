extension Member {
    /// A member as the API describes them.
    ///
    /// Every property but `id` is optional, because the V4 `Member` schema declares no required fields. A property is
    /// `nil` when the call did not ask for it, or when the API sent null or nothing, and `email_address` can be null.
    /// Which ones are filled is decided by the ``Fields`` passed to the operation. The field set is proposed and may
    /// change.
    public struct Entity: Equatable, Sendable, Decodable {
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

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Member.ID.self, forKey: .id)
            name = container.lenient(.name)
            mentionName = container.lenient(.mentionName)
            emailAddress = container.lenient(.emailAddress)
            role = container.lenient(.role)
            isDisabled = container.lenient(.isDisabled)
        }
    }
}
