import Foundation

extension Epic {
    /// An epic with every field the API describes, none of them optional unless the API allows null.
    ///
    /// The V4 spec marks eight fields nullable, so those are the only optional properties: `completedAt`,
    /// `completedAtOverride`, `deadline`, `externalID`, `plannedStartDate`, `requester`, `startedAt` and
    /// `startedAtOverride`. A response that leaves any other field out fails to decode.
    ///
    /// The request leaves `fields` out, so the API returns every field. The ones ``Epic/Field`` does not name, such as
    /// `entity_type`, are ignored. The embedded lists hold the first few items only: read a list's total for the count.
    public struct Full: FieldsModel, Equatable {
        public static var fields: Fields<Epic.Field> {
            .all
        }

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

        public init(from decoder: any Decoder) throws {
            let container = try FieldContainer<Field>(decoder)

            id = try container.decode(Field.id)
            name = try container.decode(Field.name)
            description = try container.decode(Field.description)
            epicState = try container.decode(Field.epicState)
            healths = try container.decode(Field.healths)
            stories = try container.decode(Field.stories)
            owners = try container.decode(Field.owners)
            followers = try container.decode(Field.followers)
            comments = try container.decode(Field.comments)
            objectives = try container.decode(Field.objectives)
            updatedAt = try container.decode(Field.updatedAt)
            completedAt = try container.decode(Field.completedAt)
            appURL = try container.decode(Field.appURL)
            archived = try container.decode(Field.archived)
            started = try container.decode(Field.started)
            completed = try container.decode(Field.completed)
            deadline = try container.decode(Field.deadline)
            plannedStartDate = try container.decode(Field.plannedStartDate)
            startedAt = try container.decode(Field.startedAt)
            requester = try container.decode(Field.requester)
            labels = try container.decode(Field.labels)
            teams = try container.decode(Field.teams)
            uri = try container.decode(Field.uri)
            externalID = try container.decode(Field.externalID)
            createdAt = try container.decode(Field.createdAt)
            startedAtOverride = try container.decode(Field.startedAtOverride)
            completedAtOverride = try container.decode(Field.completedAtOverride)
            mentionedMembers = try container.decode(Field.mentionedMembers)
            mentionedTeams = try container.decode(Field.mentionedTeams)
        }
    }
}
