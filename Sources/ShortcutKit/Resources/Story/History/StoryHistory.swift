import Foundation

/// The history of a story: each change to one of its attributes, oldest first by default.
///
/// ```swift
/// for try await change in client.stories(id).history.all(attributes: [.workflowState]) {
///     print(change.timestamp, change.adds)
/// }
/// ```
public enum StoryHistory {
    /// An attribute of a story that history is tracked for, which is also how a history can be filtered.
    ///
    /// The API lists the attributes tracked today and says more will be added, so any other value decodes to
    /// ``unknown(_:)`` and is sent back unchanged.
    public enum Attribute: UnknownSafeEnum {
        case archived
        case blocked
        case blocker
        case branches
        case checklistItems
        case commits
        case completed
        case customFieldValues
        case deadline
        case description
        case epic
        case estimate
        case followers
        case iterations
        case labels
        case mentionedMembers
        case name
        case owners
        case parentStory
        case project
        case requester
        case started
        case storyLinks
        case storyType
        case team
        case workflowState
        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "archived": self = .archived
            case "blocked": self = .blocked
            case "blocker": self = .blocker
            case "branches": self = .branches
            case "checklist_items": self = .checklistItems
            case "commits": self = .commits
            case "completed": self = .completed
            case "custom_field_values": self = .customFieldValues
            case "deadline": self = .deadline
            case "description": self = .description
            case "epic": self = .epic
            case "estimate": self = .estimate
            case "followers": self = .followers
            case "iterations": self = .iterations
            case "labels": self = .labels
            case "mentioned_members": self = .mentionedMembers
            case "name": self = .name
            case "owners": self = .owners
            case "parent_story": self = .parentStory
            case "project": self = .project
            case "requester": self = .requester
            case "started": self = .started
            case "story_links": self = .storyLinks
            case "story_type": self = .storyType
            case "team": self = .team
            case "workflow_state": self = .workflowState
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .archived: "archived"
            case .blocked: "blocked"
            case .blocker: "blocker"
            case .branches: "branches"
            case .checklistItems: "checklist_items"
            case .commits: "commits"
            case .completed: "completed"
            case .customFieldValues: "custom_field_values"
            case .deadline: "deadline"
            case .description: "description"
            case .epic: "epic"
            case .estimate: "estimate"
            case .followers: "followers"
            case .iterations: "iterations"
            case .labels: "labels"
            case .mentionedMembers: "mentioned_members"
            case .name: "name"
            case .owners: "owners"
            case .parentStory: "parent_story"
            case .project: "project"
            case .requester: "requester"
            case .started: "started"
            case .storyLinks: "story_links"
            case .storyType: "story_type"
            case .team: "team"
            case .workflowState: "workflow_state"
            case .unknown(let value): value
            }
        }
    }

    /// What happened to the attribute.
    public enum Action: UnknownSafeEnum {
        case create
        case update
        case delete

        /// A commit or branch was pushed to a connected repository.
        case push

        /// The change was made by a bulk update, such as archiving several epics in one request.
        case bulkUpdate
        case unknown(String)

        public init(rawValue: String) {
            switch rawValue {
            case "create": self = .create
            case "update": self = .update
            case "delete": self = .delete
            case "push": self = .push
            case "bulk-update": self = .bulkUpdate
            default: self = .unknown(rawValue)
            }
        }

        public var rawValue: String {
            switch self {
            case .create: "create"
            case .update: "update"
            case .delete: "delete"
            case .push: "push"
            case .bulkUpdate: "bulk-update"
            case .unknown(let value): value
            }
        }
    }

    /// Who made a change.
    public enum Actor: Decodable, Hashable, Sendable {
        /// A member of the workspace.
        case member(Member.Slim)

        /// Anything else the API names, such as the `vcs-identity:slim` of a change driven by an external VCS identity.
        /// It holds the API's `entity_type`.
        case other(entityType: String)

        private enum CodingKeys: String, CodingKey {
            case entityType = "entity_type"
        }

        public init(from decoder: any Decoder) throws {
            let entityType = try decoder.container(keyedBy: CodingKeys.self).decode(String.self, forKey: .entityType)

            self =
                entityType == "member:slim" ? .member(try Member.Slim(from: decoder)) : .other(entityType: entityType)
        }
    }
}
