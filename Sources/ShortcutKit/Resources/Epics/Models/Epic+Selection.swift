import Foundation

extension Epic {
    /// An epic with the fields the caller chose.
    ///
    /// Every property but `id` is optional, because the fields are picked at run time with ``Shape/fields(_:)`` and the
    /// compiler cannot know which were asked for. A property is `nil` when it was not asked for. A field that was asked
    /// for is read as the spec says it is: if the spec does not allow null, the field must be there and not null, or
    /// decoding throws ``ShortcutError/decoding(_:)``, as it does for ``Slim`` and ``Full``. A field the spec allows to
    /// be null (`completed_at`, `completed_at_override`, `deadline`, `external_id`, `planned_start_date`, `requester`,
    /// `started_at` and `started_at_override`) is `nil` when it is missing or null. For properties that are not
    /// optional, define your own model.
    public struct Selection: Identifiable, Equatable, Sendable, Decodable {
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
        public let owners: EmbeddedList<Member.Slim>?

        /// The members following the epic.
        public let followers: EmbeddedList<Member.Slim>?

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
        public let requester: Member.Slim?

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
        public let mentionedMembers: EmbeddedList<Member.Slim>?

        /// The teams mentioned in the epic.
        public let mentionedTeams: EmbeddedList<Team.Reference>?

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.ID.self, forKey: .id)
            name = try container.selected(.name)
            description = try container.selected(.description)
            state = try container.selected(.state)
            healths = try container.selected(.healths)
            stories = try container.selected(.stories)
            owners = try container.selected(.owners)
            followers = try container.selected(.followers)
            comments = try container.selected(.comments)
            objectives = try container.selected(.objectives)
            updatedAt = try container.selected(.updatedAt)
            completedAt = try container.selected(.completedAt, nullable: true)
            appURL = try container.selected(.appURL)
            isArchived = try container.selected(.isArchived)
            isStarted = try container.selected(.isStarted)
            isCompleted = try container.selected(.isCompleted)
            deadline = try container.selected(.deadline, nullable: true)
            plannedStartDate = try container.selected(.plannedStartDate, nullable: true)
            startedAt = try container.selected(.startedAt, nullable: true)
            requester = try container.selected(.requester, nullable: true)
            labels = try container.selected(.labels)
            teams = try container.selected(.teams)
            uri = try container.selected(.uri)
            externalID = try container.selected(.externalID, nullable: true)
            createdAt = try container.selected(.createdAt)
            startedAtOverride = try container.selected(.startedAtOverride, nullable: true)
            completedAtOverride = try container.selected(.completedAtOverride, nullable: true)
            mentionedMembers = try container.selected(.mentionedMembers)
            mentionedTeams = try container.selected(.mentionedTeams)
        }
    }
}
