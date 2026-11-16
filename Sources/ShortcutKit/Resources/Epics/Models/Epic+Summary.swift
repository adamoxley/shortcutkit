import Foundation

extension Epic {
    /// An epic with what a list of epics shows: its state, health, and the first entries and totals of its stories,
    /// owners, followers, comments and objectives, all from one response.
    ///
    /// The V4 `Epic` schema declares no required fields, so everything but `id` is optional. `id` is required because
    /// a list needs it to tell epics apart. An epic without one fails its whole page as a decoding error, and is never
    /// skipped. The field set is proposed and may change.
    public struct Summary: Projection, Equatable {
        /// The epic's identifier.
        public let id: Epic.ID

        /// The epic's name.
        public let name: String?

        /// The epic's description.
        public let description: String?

        /// The epic's workflow state.
        public let state: Epic.State.Reference?

        /// The epic's health updates, latest first as the API orders them.
        public let healths: EmbeddedList<Epic.Health.Reference>?

        /// The epic's stories.
        public let stories: EmbeddedList<Story.Reference>?

        /// The epic's owners.
        public let owners: EmbeddedList<Member.Reference>?

        /// The members following the epic.
        public let followers: EmbeddedList<Member.Reference>?

        /// The epic's comments.
        public let comments: EmbeddedList<Comment.Reference>?

        /// The objectives the epic belongs to.
        public let objectives: EmbeddedList<Objective.Reference>?

        /// When the epic last changed.
        public let updatedAt: Date?

        /// When the epic was completed, or `nil` if it has not been or the API did not send it.
        public let completedAt: Date?

        public static let fields = [
            "id", "name", "description", "epic_state", "healths", "stories", "owners", "followers", "comments",
            "objectives", "updated_at", "completed_at",
        ]

        private enum CodingKeys: String, CodingKey {
            case id, name, description, healths, stories, owners, followers, comments, objectives
            case state = "epic_state"
            case updatedAt = "updated_at"
            case completedAt = "completed_at"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Epic.ID.self, forKey: .id)
            name = container.lenient(.name)
            description = container.lenient(.description)
            state = container.lenient(.state)
            healths = container.lenient(.healths)
            stories = container.lenient(.stories)
            owners = container.lenient(.owners)
            followers = container.lenient(.followers)
            comments = container.lenient(.comments)
            objectives = container.lenient(.objectives)
            updatedAt = container.lenient(.updatedAt)
            completedAt = container.lenient(.completedAt)
        }
    }
}
