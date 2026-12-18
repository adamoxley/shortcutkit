import Foundation

/// The history of an epic: each change to one of its attributes, oldest first by default.
///
/// ```swift
/// for try await change in client.epics(id).history.all(attributes: [.epicState]) {
///     print(change.timestamp, change.adds)
/// }
/// ```
public enum EpicHistory {
    /// An attribute of an epic that history is tracked for, which is also how a history can be filtered.
    ///
    /// The API lists the attributes tracked today and says other changes are not included, so any other value decodes
    /// to ``unknown(_:)`` and is sent back unchanged.
    public enum Attribute: UnknownSafeEnum {
        case archived
        case completed
        case deadline
        case description
        case epicState
        case followers
        case healths
        case labels
        case name
        case objectives
        case owners
        case plannedStartDate
        case requester
        case started
        case stories
        case teams
        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "archived": self = .archived
            case "completed": self = .completed
            case "deadline": self = .deadline
            case "description": self = .description
            case "epic_state": self = .epicState
            case "followers": self = .followers
            case "healths": self = .healths
            case "labels": self = .labels
            case "name": self = .name
            case "objectives": self = .objectives
            case "owners": self = .owners
            case "planned_start_date": self = .plannedStartDate
            case "requester": self = .requester
            case "started": self = .started
            case "stories": self = .stories
            case "teams": self = .teams
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .archived: "archived"
            case .completed: "completed"
            case .deadline: "deadline"
            case .description: "description"
            case .epicState: "epic_state"
            case .followers: "followers"
            case .healths: "healths"
            case .labels: "labels"
            case .name: "name"
            case .objectives: "objectives"
            case .owners: "owners"
            case .plannedStartDate: "planned_start_date"
            case .requester: "requester"
            case .started: "started"
            case .stories: "stories"
            case .teams: "teams"
            case .unknown(let value): value
            }
        }
    }

    /// What happened to the attribute. It is the same type a story's history uses.
    public typealias Action = StoryHistory.Action

    /// Who made a change. It is the same type a story's history uses. The first ``Attribute/epicState`` entry of an
    /// epic made before epic states existed has no actor.
    public typealias Actor = StoryHistory.Actor
}
