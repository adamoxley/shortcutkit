import Foundation

extension Epic {
    /// An epic with every field the API describes.
    ///
    /// The request leaves `fields` out, so the API returns every field. Every property but `id` is optional, because
    /// decoding is lenient: a field the response leaves out, sends as null or sends as a value of an unexpected type
    /// reads as `nil`, and the epic and its page still decode. Each of those is reported to the client's observer when
    /// it is not expected: a field missing, null where the spec does not allow null, or of the wrong type. A field the
    /// spec allows to be null (`completedAt`, `completedAtOverride`, `deadline`, `externalID`, `plannedStartDate`,
    /// `requester`, `startedAt` and `startedAtOverride`) is not reported when it is null, because that is how the API
    /// says nothing is set.
    ///
    /// The ones ``Epic/Field`` does not name, such as `entity_type`, are ignored. The embedded lists hold the first few
    /// items only: read a list's total for the count. For properties that are not optional, define your own model.
    public struct Full: FieldsModel, Equatable {
        public static var fields: Fields<Epic.Field> {
            .all
        }

        /// The epic's identifier.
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
            name = container.field(.name)
            description = container.field(.description)
            state = container.field(.state)
            healths = container.field(.healths)
            stories = container.field(.stories)
            owners = container.field(.owners)
            followers = container.field(.followers)
            comments = container.field(.comments)
            objectives = container.field(.objectives)
            updatedAt = container.field(.updatedAt)
            completedAt = container.field(.completedAt, nullable: true)
            appURL = container.field(.appURL)
            isArchived = container.field(.isArchived)
            isStarted = container.field(.isStarted)
            isCompleted = container.field(.isCompleted)
            deadline = container.field(.deadline, nullable: true)
            plannedStartDate = container.field(.plannedStartDate, nullable: true)
            startedAt = container.field(.startedAt, nullable: true)
            requester = container.field(.requester, nullable: true)
            labels = container.field(.labels)
            teams = container.field(.teams)
            uri = container.field(.uri)
            externalID = container.field(.externalID, nullable: true)
            createdAt = container.field(.createdAt)
            startedAtOverride = container.field(.startedAtOverride, nullable: true)
            completedAtOverride = container.field(.completedAtOverride, nullable: true)
            mentionedMembers = container.field(.mentionedMembers)
            mentionedTeams = container.field(.mentionedTeams)
        }
    }
}
