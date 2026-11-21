import Foundation
import ShortcutKit

/// The fields a list of epics showed before shapes existed, as a model of the test's own, so the list tests ask for a
/// realistic set of fields and read the embedded lists they come back with.
@Entity(Epic.Field.self)
struct EpicSummary {
    let id: Epic.ID
    let name: String?
    let description: String?
    let epicState: Epic.State.Slim?
    let healths: EmbeddedList<Epic.Health.Slim>?
    let stories: EmbeddedList<Story.Slim>?
    let owners: EmbeddedList<Member.Slim>?
    let followers: EmbeddedList<Member.Slim>?
    let comments: EmbeddedList<ShortcutKit.Comment.Slim>?
    let objectives: EmbeddedList<Objective.Slim>?
    let updatedAt: Date?
    let completedAt: Date?
}

/// The summary's fields plus an epic's flags, dates, requester, labels and teams.
@Entity(Epic.Field.self)
struct EpicDetail {
    let id: Epic.ID
    let name: String?
    let description: String?
    let epicState: Epic.State.Slim?
    let healths: EmbeddedList<Epic.Health.Slim>?
    let stories: EmbeddedList<Story.Slim>?
    let owners: EmbeddedList<Member.Slim>?
    let followers: EmbeddedList<Member.Slim>?
    let comments: EmbeddedList<ShortcutKit.Comment.Slim>?
    let objectives: EmbeddedList<Objective.Slim>?
    let updatedAt: Date?
    let completedAt: Date?
    let appURL: URL?
    let archived: Bool?
    let started: Bool?
    let completed: Bool?
    let deadline: Date?
    let plannedStartDate: Date?
    let startedAt: Date?
    let requester: Member.Slim?
    let labels: EmbeddedList<Label.Slim>?
    let teams: EmbeddedList<Team.Slim>?
}

/// Just an epic's name, for a test that needs a model that fails only because an item has no `id`.
@Entity(Epic.Field.self)
struct EpicName {
    let id: Epic.ID
    let name: String
}
