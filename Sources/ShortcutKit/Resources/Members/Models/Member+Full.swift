import Foundation

extension Member {
    /// A member with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `email_address` nullable, because bot and application users have none, so it is the only
    /// optional property. A response that leaves any other field out fails to decode.
    ///
    /// The request names every field in ``Member/Field``, so the API leaves out any field that is not in it, such as
    /// `agent`. The embedded `teams` list holds the first few teams only: read its total for the count.
    @Entity(Member.Field.self)
    public struct Full: Equatable {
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
    }
}
