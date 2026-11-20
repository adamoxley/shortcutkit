import Foundation

extension Iteration {
    /// An iteration with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `description` nullable, so it is the only optional property. A response that leaves any other
    /// field out fails to decode. The spec types `start_date` and `end_date` as plain strings, so they are kept as the
    /// API sends them.
    ///
    /// The request names every field in ``Iteration/Field``, so the API leaves out any field that is not in it, such
    /// as `entity_type`. The embedded lists hold the first few items only: read a list's total for the count.
    @Entity(Iteration.Field.self)
    public struct Full: Equatable {
        /// The iteration's identifier.
        public let id: Iteration.ID

        /// The iteration's name.
        public let name: String

        /// The iteration's description, or `nil` when it has none.
        public let description: String?

        /// The day the iteration starts, as the API writes it.
        public let startDate: String

        /// The day the iteration ends, as the API writes it.
        public let endDate: String

        /// The address of the iteration's page on the web.
        public let appURL: URL

        /// When the iteration was created.
        public let createdAt: Date

        /// When the iteration last changed.
        public let updatedAt: Date

        /// The address of the iteration in the API.
        public let uri: URL

        /// The iteration's stories.
        public let stories: EmbeddedList<Story.Slim>

        /// The teams the iteration belongs to.
        public let teams: EmbeddedList<Team.Slim>

        /// The teams associated with the iteration.
        public let associatedTeams: EmbeddedList<Team.Slim>

        /// The members following the iteration.
        public let followers: EmbeddedList<Member.Slim>

        /// The labels on the iteration's stories.
        public let labels: EmbeddedList<Label.Slim>

        /// The members mentioned in the iteration.
        public let mentionedMembers: EmbeddedList<Member.Slim>

        /// The teams mentioned in the iteration.
        public let mentionedTeams: EmbeddedList<Team.Slim>
    }
}
