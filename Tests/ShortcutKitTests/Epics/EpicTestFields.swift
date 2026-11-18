import Foundation
import ShortcutKit

/// The fields a list of epics showed before shapes existed, as a model of the test's own, so the list tests ask for a
/// realistic set of fields and read the embedded lists they come back with.
struct EpicSummary: FieldsModel {
    static var fields: Fields<Epic.Field> {
        [
            .name, .description, .state, .healths, .stories, .owners, .followers, .comments, .objectives, .updatedAt,
            .completedAt,
        ]
    }

    let id: Epic.ID
    let name: String?
    let description: String?
    let state: Epic.State.Slim?
    let healths: EmbeddedList<Epic.Health.Slim>?
    let stories: EmbeddedList<Story.Slim>?
    let owners: EmbeddedList<Member.Slim>?
    let followers: EmbeddedList<Member.Slim>?
    let comments: EmbeddedList<Comment.Slim>?
    let objectives: EmbeddedList<Objective.Slim>?
    let updatedAt: Date?
    let completedAt: Date?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Field.self)

        id = try container.decode(Epic.ID.self, forKey: .id)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        state = try container.decodeIfPresent(Epic.State.Slim.self, forKey: .state)
        healths = try container.decodeIfPresent(EmbeddedList<Epic.Health.Slim>.self, forKey: .healths)
        stories = try container.decodeIfPresent(EmbeddedList<Story.Slim>.self, forKey: .stories)
        owners = try container.decodeIfPresent(EmbeddedList<Member.Slim>.self, forKey: .owners)
        followers = try container.decodeIfPresent(EmbeddedList<Member.Slim>.self, forKey: .followers)
        comments = try container.decodeIfPresent(EmbeddedList<Comment.Slim>.self, forKey: .comments)
        objectives = try container.decodeIfPresent(EmbeddedList<Objective.Slim>.self, forKey: .objectives)
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
        completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)
    }
}

/// The summary's fields plus an epic's flags, dates, requester, labels and teams.
struct EpicDetail: FieldsModel {
    static var fields: Fields<Epic.Field> {
        EpicSummary.fields.adding(
            .appURL, .isArchived, .isStarted, .isCompleted, .deadline, .plannedStartDate, .startedAt, .requester,
            .labels, .teams
        )
    }

    let id: Epic.ID
    let name: String?
    let appURL: URL?
    let isArchived: Bool?
    let isStarted: Bool?
    let isCompleted: Bool?
    let state: Epic.State.Slim?
    let deadline: Date?
    let plannedStartDate: Date?
    let startedAt: Date?
    let completedAt: Date?
    let requester: Member.Slim?
    let owners: EmbeddedList<Member.Slim>?
    let labels: EmbeddedList<Label.Slim>?
    let teams: EmbeddedList<Team.Slim>?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Field.self)

        id = try container.decode(Epic.ID.self, forKey: .id)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        appURL = try container.decodeIfPresent(URL.self, forKey: .appURL)
        isArchived = try container.decodeIfPresent(Bool.self, forKey: .isArchived)
        isStarted = try container.decodeIfPresent(Bool.self, forKey: .isStarted)
        isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted)
        state = try container.decodeIfPresent(Epic.State.Slim.self, forKey: .state)
        deadline = try container.decodeIfPresent(Date.self, forKey: .deadline)
        plannedStartDate = try container.decodeIfPresent(Date.self, forKey: .plannedStartDate)
        startedAt = try container.decodeIfPresent(Date.self, forKey: .startedAt)
        completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)
        requester = try container.decodeIfPresent(Member.Slim.self, forKey: .requester)
        owners = try container.decodeIfPresent(EmbeddedList<Member.Slim>.self, forKey: .owners)
        labels = try container.decodeIfPresent(EmbeddedList<Label.Slim>.self, forKey: .labels)
        teams = try container.decodeIfPresent(EmbeddedList<Team.Slim>.self, forKey: .teams)
    }
}
