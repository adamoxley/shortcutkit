import Foundation

extension Epic {
    /// An epic as the API describes it.
    ///
    /// Every property but `id` is optional, because the V4 schema declares no required fields. A property is `nil` when
    /// the call did not ask for it, or when the API sent null or nothing, so which ones are filled is decided by the
    /// ``Fields`` passed to the operation. Nine properties can be null in a response (`completed_at`,
    /// `completed_at_override`, `deadline`, `external_id`, `planned_start_date`, `requester`, `started_at`,
    /// `started_at_override`), and an absent field and a null one both read as `nil`.
    public struct Entity: Equatable, Sendable, Decodable {
        /// The epic's identifier. It is always asked for.
        public let id: Epic.ID

        /// The epic's name.
        public let name: String?

        /// The epic's description.
        public let description: String?

        /// The epic's workflow state.
        public let state: Epic.State.Reference?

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

        /// When the epic last changed.
        public let updatedAt: Date?

        /// When the epic was completed, or `nil` if it has not been.
        public let completedAt: Date?

        /// The address of the epic's page on the web.
        public let appURL: URL?

        /// Whether the epic is archived.
        public let isArchived: Bool?

        /// Whether the epic has been started.
        public let isStarted: Bool?

        /// Whether the epic is completed.
        public let isCompleted: Bool?

        /// The date the epic is due, or `nil` if it has none.
        public let deadline: Date?

        /// The date the epic is planned to start, or `nil` if it has none.
        public let plannedStartDate: Date?

        /// When the epic was started, or `nil` if it has not been.
        public let startedAt: Date?

        /// The member who requested the epic, or `nil` if there is none.
        public let requester: Member.Reference?

        /// The epic's labels.
        public let labels: EmbeddedList<Label.Reference>?

        /// The teams the epic belongs to.
        public let teams: EmbeddedList<Team.Reference>?

        /// The address of the epic in the API.
        public let uri: URL?

        /// An identifier from another system, or `nil` if there is none.
        public let externalID: String?

        /// When the epic was created.
        public let createdAt: Date?

        /// The date set to override when the epic counts as started, or `nil` if there is none.
        public let startedAtOverride: Date?

        /// The date set to override when the epic counts as completed, or `nil` if there is none.
        public let completedAtOverride: Date?

        /// The members mentioned in the epic.
        public let mentionedMembers: EmbeddedList<Member.Reference>?

        /// The teams mentioned in the epic.
        public let mentionedTeams: EmbeddedList<Team.Reference>?

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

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
            appURL = container.lenient(.appURL)
            isArchived = container.lenient(.isArchived)
            isStarted = container.lenient(.isStarted)
            isCompleted = container.lenient(.isCompleted)
            deadline = container.lenient(.deadline)
            plannedStartDate = container.lenient(.plannedStartDate)
            startedAt = container.lenient(.startedAt)
            requester = container.lenient(.requester)
            labels = container.lenient(.labels)
            teams = container.lenient(.teams)
            uri = container.lenient(.uri)
            externalID = container.lenient(.externalID)
            createdAt = container.lenient(.createdAt)
            startedAtOverride = container.lenient(.startedAtOverride)
            completedAtOverride = container.lenient(.completedAtOverride)
            mentionedMembers = container.lenient(.mentionedMembers)
            mentionedTeams = container.lenient(.mentionedTeams)
        }
    }
}
