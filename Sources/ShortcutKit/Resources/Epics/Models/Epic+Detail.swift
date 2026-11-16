import Foundation

extension Epic {
    /// An epic with everything the SDK reads from one: the summary's fields, its dates and flags, its requester, and
    /// its labels and teams.
    ///
    /// The V4 `Epic` schema declares no required fields, so everything but `id` is optional. Eight properties can be
    /// null in a response (`completed_at`, `completed_at_override`, `deadline`, `external_id`, `planned_start_date`,
    /// `requester`, `started_at` and `started_at_override`), and an absent field and a null one both read as `nil`. The
    /// field set is proposed and may change.
    public struct Detail: Projection, Equatable {
        /// The epic's identifier.
        public let id: Epic.ID

        /// The epic's name.
        public let name: String?

        /// The epic's description.
        public let description: String?

        /// The address of the epic's page on the web.
        public let appURL: URL?

        /// Whether the epic is archived.
        public let isArchived: Bool?

        /// Whether the epic has been started.
        public let isStarted: Bool?

        /// Whether the epic is completed.
        public let isCompleted: Bool?

        /// The epic's workflow state.
        public let state: Epic.State.Reference?

        /// The date the epic is due, or `nil` if it has none.
        public let deadline: Date?

        /// The date the epic is planned to start, or `nil` if it has none.
        public let plannedStartDate: Date?

        /// When the epic was started, or `nil` if it has not been.
        public let startedAt: Date?

        /// When the epic was completed, or `nil` if it has not been.
        public let completedAt: Date?

        /// When the epic last changed.
        public let updatedAt: Date?

        /// The member who requested the epic, or `nil` if there is none.
        public let requester: Member.Reference?

        /// The epic's health updates.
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

        /// The epic's labels.
        public let labels: EmbeddedList<Label.Reference>?

        /// The teams the epic belongs to.
        public let teams: EmbeddedList<Team.Reference>?

        public static let fields =
            Summary.fields + [
                "app_url", "archived", "started", "completed", "deadline", "planned_start_date", "started_at",
                "requester",
                "labels", "teams",
            ]

        private enum CodingKeys: String, CodingKey {
            case id, name, description, deadline, requester, healths, stories, owners, followers, comments, objectives
            case labels, teams
            case appURL = "app_url"
            case isArchived = "archived"
            case isStarted = "started"
            case isCompleted = "completed"
            case state = "epic_state"
            case plannedStartDate = "planned_start_date"
            case startedAt = "started_at"
            case completedAt = "completed_at"
            case updatedAt = "updated_at"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            id = try container.decode(Epic.ID.self, forKey: .id)
            name = container.lenient(.name)
            description = container.lenient(.description)
            appURL = container.lenient(.appURL)
            isArchived = container.lenient(.isArchived)
            isStarted = container.lenient(.isStarted)
            isCompleted = container.lenient(.isCompleted)
            state = container.lenient(.state)
            deadline = container.lenient(.deadline)
            plannedStartDate = container.lenient(.plannedStartDate)
            startedAt = container.lenient(.startedAt)
            completedAt = container.lenient(.completedAt)
            updatedAt = container.lenient(.updatedAt)
            requester = container.lenient(.requester)
            healths = container.lenient(.healths)
            stories = container.lenient(.stories)
            owners = container.lenient(.owners)
            followers = container.lenient(.followers)
            comments = container.lenient(.comments)
            objectives = container.lenient(.objectives)
            labels = container.lenient(.labels)
            teams = container.lenient(.teams)
        }
    }
}
