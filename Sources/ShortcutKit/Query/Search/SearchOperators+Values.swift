import Foundation

/// An operator whose value is a member, written as `name:mention` with the member's mention name.
public protocol SearchMentionOperator: SearchOperator where Value == Member.Full {
    // `operatorName` is the requirement of `SearchOperator`.
}

extension SearchMentionOperator {
    public static func term(for member: Member.Full) throws -> SearchTerm {
        try SearchTerm(operatorName, .word(member.mentionName))
    }
}

extension SearchOperators {
    /// `owner:<mention name>`: what is owned by a member, by the member's mention name without the `@`. Accepted by
    /// stories and epics. The API finds nothing for a member's identifier.
    ///
    /// A mention name with whitespace in it makes the filter throw ``ShortcutError/validation(fields:response:)`` when
    /// it is made, naming `owner`. The API reads the mention name with its case, so `owner:Adam` does not find
    /// `adam`'s work.
    public enum Owner: SearchMentionOperator { public static let operatorName = SearchTerm.Operator.owner }

    /// `requester:<mention name>`: what was requested by a member, by the member's mention name without the `@`.
    /// Accepted by stories and epics.
    public enum Requester: SearchMentionOperator { public static let operatorName = SearchTerm.Operator.requester }

    /// `id:`: the one entity with this identifier. The filter takes the identifier type of the resource it searches,
    /// such as `Story.ID`. Accepted by stories, epics, iterations and objectives.
    public enum EntityID: SearchOperator {
        public typealias Value = Int
        public static let operatorName = SearchTerm.Operator.id

        public static func term(for id: Int) throws -> SearchTerm {
            try SearchTerm(.id, .word("\(id)"))
        }
    }

    /// `team:<identifier>`: what is associated with a team, by ``Team/ID``. The API reads the team's display name too,
    /// and the SDK does not offer it, because a team can be renamed. Accepted by stories, epics and iterations.
    public enum Team: SearchOperator {
        public typealias Value = ShortcutKit.Team.ID
        public static let operatorName = SearchTerm.Operator.team

        public static func term(for id: ShortcutKit.Team.ID) throws -> SearchTerm {
            try SearchTerm(.team, .word(id.rawValue.uuidString.lowercased()))
        }
    }

    /// `objective:<identifier>`: stories in the epics of an objective, and the epics of it, by ``Objective/ID``.
    /// Accepted by stories and epics.
    public enum Objective: SearchOperator {
        public typealias Value = ShortcutKit.Objective.ID
        public static let operatorName = SearchTerm.Operator.objective

        public static func term(for id: ShortcutKit.Objective.ID) throws -> SearchTerm {
            try SearchTerm(.objective, .word("\(id.rawValue)"))
        }
    }

    /// `label:`: what has a label, by the label's name. Accepted by stories and epics.
    ///
    /// A story in an epic does not inherit the epic's labels. The API finds nothing for a label's identifier.
    public enum Label: SearchOperator {
        public typealias Value = ShortcutKit.Label.Full
        public static let operatorName = SearchTerm.Operator.label

        public static func term(for label: ShortcutKit.Label.Full) throws -> SearchTerm {
            try SearchTerm(.label, .phrase(label.name))
        }
    }

    /// `state:<identifier>`: stories in a workflow state, by ``WorkflowState/ID``. The API reads the state's name too,
    /// and the SDK does not offer it, because a state can be renamed. Accepted by stories.
    public enum WorkflowState: SearchOperator {
        public typealias Value = ShortcutKit.WorkflowState.ID
        public static let operatorName = SearchTerm.Operator.state

        public static func term(for id: ShortcutKit.WorkflowState.ID) throws -> SearchTerm {
            try SearchTerm(.state, .word("\(id.rawValue)"))
        }
    }

    /// `state:<identifier>`: epics in an epic state, by ``Epic/State/ID``. Accepted by epics.
    public enum EpicState: SearchOperator {
        public typealias Value = ShortcutKit.Epic.State.ID
        public static let operatorName = SearchTerm.Operator.state

        public static func term(for id: ShortcutKit.Epic.State.ID) throws -> SearchTerm {
            try SearchTerm(.state, .word("\(id.rawValue)"))
        }
    }

    /// `epic:<identifier>`: stories in an epic, by ``Epic/ID``. Words in the epic's title find it too, and the SDK does
    /// not offer them here, because a title can change. Accepted by stories.
    public enum Epic: SearchOperator {
        public typealias Value = ShortcutKit.Epic.ID
        public static let operatorName = SearchTerm.Operator.epic

        public static func term(for id: ShortcutKit.Epic.ID) throws -> SearchTerm {
            try SearchTerm(.epic, .word("\(id.rawValue)"))
        }
    }

    /// `workflow:<identifier>`: stories in a workflow, by ``Workflow/ID``. Shortcut's web app lists this operator, and
    /// its help article does not. Accepted by stories.
    public enum Workflow: SearchOperator {
        public typealias Value = ShortcutKit.Workflow.ID
        public static let operatorName = SearchTerm.Operator.workflow

        public static func term(for id: ShortcutKit.Workflow.ID) throws -> SearchTerm {
            try SearchTerm(.workflow, .word("\(id.rawValue)"))
        }
    }

    /// `type:feature`, `type:bug` or `type:chore`: stories of a kind. Accepted by stories.
    ///
    /// Shortcut allows one type filter per query, so a search with two that are not negated throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent.
    public enum StoryType: SearchOperator {
        public typealias Value = Story.Kind
        public static let operatorName = SearchTerm.Operator.type

        public static func term(for kind: Story.Kind) throws -> SearchTerm {
            try SearchTerm(.type, .word(kind.rawValue))
        }
    }

    /// `estimate:`: stories with a point value, such as `estimate:4`. Accepted by stories.
    public enum Estimate: SearchOperator {
        public typealias Value = Int
        public static let operatorName = SearchTerm.Operator.estimate

        public static func term(for points: Int) throws -> SearchTerm {
            try SearchTerm(.estimate, .word("\(points)"))
        }
    }

    /// `is:backlog`, `is:started`, `is:unstarted` or `is:done`: what is in any workflow state of that category.
    /// Accepted by stories and epics.
    ///
    /// Shortcut's help article lists `unstarted`, `started` and `done` only. `backlog` is accepted too, and it finds
    /// stories in a backlog state. An epic workflow has no backlog state, so `backlog` finds no epics.
    public enum Progress: String, SearchOperator, Sendable, Hashable {
        case backlog
        case started
        case unstarted
        case done

        public typealias Value = Self
        public static let operatorName = SearchTerm.Operator.progress

        public static func term(for value: Self) throws -> SearchTerm {
            try SearchTerm(.progress, .word(value.rawValue))
        }
    }

    /// `has:`: what has something, such as `has:comment` or `has:deadline`. Accepted by stories, epics and iterations,
    /// each of which has its own list of what it can have.
    public enum Has: String, SearchOperator, Sendable, Hashable {
        case owner
        case team
        case epic
        case objective
        case comment
        case task
        case label
        case deadline
        case attachment
        case pullRequest = "pr"
        case branch
        case commit

        /// `has:iteration`. Shortcut's web app lists it, and its help article does not.
        case iteration

        /// `has:external-link`. Shortcut's web app lists it, and its help article does not.
        case externalLink = "external-link"

        /// `has:external-id`. Shortcut's web app lists it, and its help article does not.
        case externalID = "external-id"

        public typealias Value = Self
        public static let operatorName = SearchTerm.Operator.has

        public static func term(for value: Self) throws -> SearchTerm {
            try SearchTerm(.has, .word(value.rawValue))
        }
    }

    /// `pr:`: stories with a pull request, by number or by address. Accepted by stories.
    public enum PullRequest: SearchOperator {
        public typealias Value = SearchPullRequest
        public static let operatorName = SearchTerm.Operator.pullRequest

        public static func term(for pullRequest: SearchPullRequest) throws -> SearchTerm {
            switch pullRequest {
            case .number(let number): try SearchTerm(.pullRequest, .word("\(number)"))
            case .url(let url): try SearchTerm(.pullRequest, .word(url.absoluteString))
            }
        }
    }

    /// `branch:`: stories with a branch of this name. Accepted by stories. A name that has whitespace in it
    /// makes the filter throw ``ShortcutError/validation(fields:response:)`` when it is made, naming `branch`.
    public enum Branch: SearchOperator {
        public typealias Value = ShortcutKit.Branch.Full
        public static let operatorName = SearchTerm.Operator.branch

        public static func term(for branch: ShortcutKit.Branch.Full) throws -> SearchTerm {
            try SearchTerm(.branch, .word(branch.name))
        }
    }

    /// `commit:`: stories with a commit, by its full hash or by address. Accepted by stories.
    public enum Commit: SearchOperator {
        public typealias Value = SearchCommit
        public static let operatorName = SearchTerm.Operator.commit

        public static func term(for commit: SearchCommit) throws -> SearchTerm {
            switch commit {
            case .hash(let hash):
                return try SearchTerm(.commit, .word(hash))

            case .url(let url):
                return try SearchTerm(.commit, .word(url.absoluteString))
            }
        }
    }

    /// `external-link:`: stories with an external link to this address. Shortcut's web app lists this operator, and
    /// its help article does not, so what it matches is not documented. Accepted by stories.
    public enum ExternalLink: SearchOperator {
        public typealias Value = URL
        public static let operatorName = SearchTerm.Operator.externalLink

        public static func term(for url: URL) throws -> SearchTerm {
            try SearchTerm(.externalLink, .word(url.absoluteString))
        }
    }
}

/// A pull request for the `pr:` operator: its number, or its address.
public enum SearchPullRequest: Sendable, Hashable, ExpressibleByIntegerLiteral {
    case number(Int)
    case url(URL)

    public init(integerLiteral value: Int) {
        self = .number(value)
    }
}

/// A commit for the `commit:` operator: its full hash, or its address.
public enum SearchCommit: Sendable, Hashable {
    case hash(String)
    case url(URL)
}

extension SearchFlags {
    /// `is:archived`: what is archived. Accepted by stories, epics and objectives.
    public enum Archived: SearchFlag { public static let term = SearchTerm(is: .archived) }

    /// `is:unestimated`: stories with no point estimate. Accepted by stories.
    public enum Unestimated: SearchFlag { public static let term = SearchTerm(is: .unestimated) }

    /// `is:blocked`: stories marked as blocked by another story. Accepted by stories.
    public enum Blocked: SearchFlag { public static let term = SearchTerm(is: .blocked) }

    /// `is:blocker`: stories marked as blocking another story. Accepted by stories.
    public enum Blocker: SearchFlag { public static let term = SearchTerm(is: .blocker) }

    /// `is:overdue`: stories and epics with a due date in the past, including a done one. Accepted by stories and
    /// epics.
    public enum Overdue: SearchFlag { public static let term = SearchTerm(is: .overdue) }
}
