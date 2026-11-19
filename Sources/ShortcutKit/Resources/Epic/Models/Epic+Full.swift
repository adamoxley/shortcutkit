import Foundation

extension Epic {
    /// An epic with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks eight fields nullable, so those are the only optional properties: `completedAt`,
    /// `completedAtOverride`, `deadline`, `externalID`, `plannedStartDate`, `requester`, `startedAt` and
    /// `startedAtOverride`. A response that leaves any other field out fails to decode.
    ///
    /// The request names every field in ``Epic/Field``, so the API leaves out any field that is not in it, such as
    /// `entity_type`. The embedded lists hold the first few items only: read a list's total for the count.
    @Entity(Epic.Field.self)
    public struct Full: Equatable {
        /// The epic's identifier.
        public let id: Epic.ID

        /// The epic's name.
        public let name: String

        /// The epic's description.
        public let description: String

        /// The epic's workflow state.
        public let epicState: Epic.State.Slim

        /// The epic's health updates.
        public let healths: EmbeddedList<Epic.Health.Slim>

        /// The epic's stories.
        public let stories: EmbeddedList<Story.Slim>

        /// The epic's owners.
        public let owners: EmbeddedList<Member.Slim>

        /// The members following the epic.
        public let followers: EmbeddedList<Member.Slim>

        /// The epic's comments.
        public let comments: EmbeddedList<Comment.Slim>

        /// The objectives the epic belongs to.
        public let objectives: EmbeddedList<Objective.Slim>

        /// When the epic last changed.
        public let updatedAt: Date

        /// When the epic was completed, or `nil` if it has not been.
        public let completedAt: Date?

        /// The address of the epic's page on the web.
        public let appURL: URL

        /// Whether the epic is archived.
        public let archived: Bool

        /// Whether the epic has been started.
        public let started: Bool

        /// Whether the epic is completed.
        public let completed: Bool

        /// The date the epic is due, or `nil` if it has none.
        public let deadline: Date?

        /// The date the epic is planned to start, or `nil` if it has none.
        public let plannedStartDate: Date?

        /// When the epic was started, or `nil` if it has not been.
        public let startedAt: Date?

        /// The member who requested the epic, or `nil` if there is none.
        public let requester: Member.Slim?

        /// The epic's labels.
        public let labels: EmbeddedList<Label.Slim>

        /// The teams the epic belongs to.
        public let teams: EmbeddedList<Team.Slim>

        /// The address of the epic in the API.
        public let uri: URL

        /// An identifier from another system, or `nil` if there is none.
        public let externalID: String?

        /// When the epic was created.
        public let createdAt: Date

        /// The date set to override when the epic counts as started, or `nil` if there is none.
        public let startedAtOverride: Date?

        /// The date set to override when the epic counts as completed, or `nil` if there is none.
        public let completedAtOverride: Date?

        /// The members mentioned in the epic.
        public let mentionedMembers: EmbeddedList<Member.Slim>

        /// The teams mentioned in the epic.
        public let mentionedTeams: EmbeddedList<Team.Slim>
    }
}
