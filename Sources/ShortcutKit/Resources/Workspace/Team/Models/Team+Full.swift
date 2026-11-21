import Foundation

extension Team {
    /// A team with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks `card_aging_mode`, `card_aging_threshold_days`, `color`, `color_key`, `default_workflow` and
    /// `mention_name` nullable, so they are the only optional properties. A response that leaves any other field out
    /// fails to decode. The embedded lists hold the first few items only: read a list's total for the count, or list
    /// the members with ``Teams/ByID/members``.
    ///
    /// The request names every field in ``Team/Field``.
    @Entity(Team.Field.self)
    public struct Full: Equatable {
        /// The team's identifier.
        public let id: Team.ID

        /// The team's name.
        public let name: String

        /// The team's description.
        public let description: String

        /// Whether the team is archived.
        public let archived: Bool

        /// The name used to @mention the team, or `nil` when it has none.
        public let mentionName: String?

        /// The team's color as a hex code such as `#6515dd`, or `nil` when it has none.
        public let color: String?

        /// The team's color from the API's fixed set, or `nil` when it has none.
        public let colorKey: Team.ColorKey?

        /// How the team's stories age on the board, or `nil` when card aging is off.
        public let cardAgingMode: Team.CardAgingMode?

        /// Days an in-progress story can go without activity before it ages, or `nil` when not set.
        public let cardAgingThresholdDays: Int?

        /// The workflow stories created in the team start in, or `nil` when it has none.
        public let defaultWorkflow: Workflow.Slim?

        /// When the team was made.
        public let createdAt: Date

        /// When the team was last changed.
        public let updatedAt: Date

        /// The address of the team's page on the web.
        public let appURL: URL

        /// The address of the team in the API.
        public let uri: URL

        /// The team's members.
        public let members: EmbeddedList<Member.Slim>

        /// The workflows the team uses.
        public let workflows: EmbeddedList<Workflow.Slim>
    }
}
