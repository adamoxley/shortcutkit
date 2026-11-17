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
        public let state: Epic.State.Reference

        /// The epic's health updates.
        public let healths: EmbeddedList<Epic.Health.Reference>

        /// The epic's stories.
        public let stories: EmbeddedList<Story.Reference>

        /// The epic's owners.
        public let owners: EmbeddedList<Member.Slim>

        /// The members following the epic.
        public let followers: EmbeddedList<Member.Slim>

        /// The epic's comments.
        public let comments: EmbeddedList<Comment.Reference>

        /// The objectives the epic belongs to.
        public let objectives: EmbeddedList<Objective.Reference>

        /// When the epic last changed.
        public let updatedAt: Date

        /// When the epic was completed, or `nil` if it has not been.
        public let completedAt: Date?

        /// The address of the epic's page on the web.
        public let appURL: URL

        /// Whether the epic is archived.
        public let isArchived: Bool

        /// Whether the epic has been started.
        public let isStarted: Bool

        /// Whether the epic is completed.
        public let isCompleted: Bool

        /// The date the epic is due, or `nil` if it has none.
        public let deadline: Date?

        /// The date the epic is planned to start, or `nil` if it has none.
        public let plannedStartDate: Date?

        /// When the epic was started, or `nil` if it has not been.
        public let startedAt: Date?

        /// The member who requested the epic, or `nil` if there is none.
        public let requester: Member.Slim?

        /// The epic's labels.
        public let labels: EmbeddedList<Label.Reference>

        /// The teams the epic belongs to.
        public let teams: EmbeddedList<Team.Reference>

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
        public let mentionedTeams: EmbeddedList<Team.Reference>

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: Field.self)

            id = try container.decode(Epic.ID.self, forKey: .id)
            name = try container.decode(String.self, forKey: .name)
            description = try container.decode(String.self, forKey: .description)
            state = try container.decode(Epic.State.Reference.self, forKey: .state)
            healths = try container.decode(EmbeddedList<Epic.Health.Reference>.self, forKey: .healths)
            stories = try container.decode(EmbeddedList<Story.Reference>.self, forKey: .stories)
            owners = try container.decode(EmbeddedList<Member.Slim>.self, forKey: .owners)
            followers = try container.decode(EmbeddedList<Member.Slim>.self, forKey: .followers)
            comments = try container.decode(EmbeddedList<Comment.Reference>.self, forKey: .comments)
            objectives = try container.decode(EmbeddedList<Objective.Reference>.self, forKey: .objectives)
            updatedAt = try container.decode(Date.self, forKey: .updatedAt)
            completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)
            appURL = try container.decode(URL.self, forKey: .appURL)
            isArchived = try container.decode(Bool.self, forKey: .isArchived)
            isStarted = try container.decode(Bool.self, forKey: .isStarted)
            isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
            deadline = try container.decodeIfPresent(Date.self, forKey: .deadline)
            plannedStartDate = try container.decodeIfPresent(Date.self, forKey: .plannedStartDate)
            startedAt = try container.decodeIfPresent(Date.self, forKey: .startedAt)
            requester = try container.decodeIfPresent(Member.Slim.self, forKey: .requester)
            labels = try container.decode(EmbeddedList<Label.Reference>.self, forKey: .labels)
            teams = try container.decode(EmbeddedList<Team.Reference>.self, forKey: .teams)
            uri = try container.decode(URL.self, forKey: .uri)
            externalID = try container.decodeIfPresent(String.self, forKey: .externalID)
            createdAt = try container.decode(Date.self, forKey: .createdAt)
            startedAtOverride = try container.decodeIfPresent(Date.self, forKey: .startedAtOverride)
            completedAtOverride = try container.decodeIfPresent(Date.self, forKey: .completedAtOverride)
            mentionedMembers = try container.decode(EmbeddedList<Member.Slim>.self, forKey: .mentionedMembers)
            mentionedTeams = try container.decode(EmbeddedList<Team.Reference>.self, forKey: .mentionedTeams)
        }
    }
}
